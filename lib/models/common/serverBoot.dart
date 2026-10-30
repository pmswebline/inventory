import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:inventory/core/config/app_config.dart';

class ServerBootstrapper {
  static const List<int> _commonLocalPorts = [3000, 3001, 3002, 3003, 3004, 3005];

  static Future<bool> ensureServerIsRunning() async {
    // 1. Reload config from disk first in case it was updated by backend or another process
    await AppConfig.loadConfig();
    final String serverUrl = AppConfig.baseUrl;

    // 2. Ping the configured URL first
    if (await _pingServer(serverUrl)) {
      return true; // Already alive and responding!
    }

    // 3. Network check: are we connecting to localhost or a remote host?
    final bool isLocalHost =
        serverUrl.contains('127.0.0.1') || serverUrl.contains('localhost');

    if (!isLocalHost) {
      // Remote terminal: retry ping a few times in case of temporary network latency
      for (int i = 0; i < 3; i++) {
        await Future.delayed(const Duration(milliseconds: 800));
        if (await _pingServer(serverUrl)) return true;
      }
      print("Client Mode: Cannot reach Main Server at $serverUrl. Waking up aborted.");
      return false;
    }

    // 4. Localhost: check if the backend is ALREADY running on another port!
    // Often inventory_server shifted to 3000, 3001, etc. due to port collisions
    for (final port in _commonLocalPorts) {
      final String probeUrl = 'http://127.0.0.1:$port';
      if (probeUrl != serverUrl && await _pingServer(probeUrl)) {
        print("Discovered active local server at $probeUrl");
        AppConfig.baseUrl = probeUrl;
        try {
          await AppConfig.saveConfig(probeUrl, AppConfig.outlets);
        } catch (_) {}
        return true;
      }
    }

    // 5. If not running on any port, wake up the local server (Windows)
    if (Platform.isWindows) {
      try {
        final List<String> searchDirs = [
          AppConfig.resolveAppDirectory(),
          File(Platform.resolvedExecutable).parent.path,
          Directory.current.path,
          r'C:\Inventory',
          p.join(Directory.current.path, 'pms_backend'),
          p.join(AppConfig.resolveAppDirectory(), 'pms_backend'),
        ];

        // Deduplicate dirs
        final Set<String> uniqueDirs = {};
        for (final dir in searchDirs) {
          try {
            if (Directory(dir).existsSync()) {
              uniqueDirs.add(Directory(dir).resolveSymbolicLinksSync());
            }
          } catch (_) {}
        }

        String? workingDir;
        String? executableToRun;
        List<String> commandArgs = [];

        for (final dir in uniqueDirs) {
          final vbs = p.join(dir, 'run_hidden.vbs');
          if (File(vbs).existsSync()) {
            workingDir = dir;
            executableToRun = 'wscript.exe';
            commandArgs = [vbs];
            break;
          }

          final invServerExe = p.join(dir, 'inventory_server.exe');
          if (File(invServerExe).existsSync()) {
            workingDir = dir;
            executableToRun = invServerExe;
            commandArgs = [];
            break;
          }

          final serverExe = p.join(dir, 'server.exe');
          if (File(serverExe).existsSync()) {
            workingDir = dir;
            executableToRun = serverExe;
            commandArgs = [];
            break;
          }

          final serverJs = p.join(dir, 'server.js');
          if (File(serverJs).existsSync()) {
            workingDir = dir;
            executableToRun = 'node';
            commandArgs = ['server.js'];
            break;
          }
        }

        if (executableToRun != null && workingDir != null) {
          print("Waking up server from: $workingDir using $executableToRun");
          await Process.start(
            executableToRun,
            commandArgs,
            workingDirectory: workingDir,
            mode: ProcessStartMode.detached,
          );
        } else {
          print("Could not find server executable or script in any known location.");
        }

        // 6. Wait & poll for the server to come online (up to 10 seconds)
        for (int i = 0; i < 10; i++) {
          await Future.delayed(const Duration(seconds: 1));

          // Reload config if backend wrote its assigned port to server_config.json
          await AppConfig.loadConfig();
          if (await _pingServer(AppConfig.baseUrl)) {
            return true;
          }

          // Probe common ports
          for (final port in _commonLocalPorts) {
            final String probeUrl = 'http://127.0.0.1:$port';
            if (await _pingServer(probeUrl)) {
              print("Server came online on $probeUrl");
              AppConfig.baseUrl = probeUrl;
              try {
                await AppConfig.saveConfig(probeUrl, AppConfig.outlets);
              } catch (_) {}
              return true;
            }
          }
        }
      } catch (e) {
        print("Failed to start local server: $e");
        return false;
      }
    }

    return false;
  }

  static Future<bool> _pingServer(String baseUrl) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(milliseconds: 1500));

      return res.statusCode == 200;
    } catch (e) {
      return false; // Connection refused / timeout
    }
  }
}
