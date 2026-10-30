import 'package:flutter/material.dart';
import 'package:inventory/screens/splash_screen.dart';

import '../../core/config/app_config.dart';
import '../../models/common/serverBoot.dart';
import '../dashboard/server_config_screen.dart';

class ServerErrorScreen extends StatefulWidget {
  const ServerErrorScreen({super.key});

  @override
  State<ServerErrorScreen> createState() => _ServerErrorScreenState();
}

class _ServerErrorScreenState extends State<ServerErrorScreen> {
  bool _isRetrying = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            const Text(
              "Server Not Running",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Could not connect to:\n${AppConfig.baseUrl}",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _isRetrying
                      ? null
                      : () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ServerConfigScreen(),
                            ),
                          );
                          if (mounted) {
                            setState(() {});
                          }
                        },
                  icon: const Icon(Icons.edit),
                  label: const Text("Edit Config"),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: _isRetrying
                      ? null
                      : () async {
                          final navigator = Navigator.of(context);
                          final messenger = ScaffoldMessenger.of(context);

                          setState(() {
                            _isRetrying = true;
                          });

                          final started =
                              await ServerBootstrapper.ensureServerIsRunning();
                          await AppConfig.loadConfig();

                          if (!mounted) return;
                          setState(() {
                            _isRetrying = false;
                          });

                          if (started) {
                            navigator.pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => const SplashScreen(),
                              ),
                            );
                          } else {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Could not connect to or wake up the server at ${AppConfig.baseUrl}.\n"
                                  "Please check if the backend service is running or click 'Edit Config'.",
                                ),
                                backgroundColor: Colors.red.shade700,
                                duration: const Duration(seconds: 4),
                              ),
                            );
                          }
                        },
                  icon: _isRetrying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(_isRetrying ? "Waking up server..." : "Retry Connection"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
