import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';

class BackupService {
  static Future<Map<String, dynamic>> getCloudStatus() async {
    final res = await ApiClient.get(ApiEndpoints.backupStatus);
    return Map<String, dynamic>.from(res as Map);
  }

  static Future<DateTime> uploadCloudBackupNow() async {
    final res = await ApiClient.post(ApiEndpoints.uploadCloudBackupNow, {});
    final value = res['uploadedAt'];
    final milliseconds = value is int ? value : int.tryParse('$value');
    return DateTime.fromMillisecondsSinceEpoch(
      milliseconds ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  static Future<String> checkStatus() async {
    try {
      final res = await ApiClient.get(ApiEndpoints.backupStatus);

      if (res['success'] == true) {
        return res['alert'] ?? 'NONE';
      }

      return 'NONE';
    } catch (e) {
      debugPrint("Error checking backup status: $e");
      return 'NONE';
    }
  }

  static Future<bool> syncLatest() async {
    try {
      final res = await ApiClient.get(ApiEndpoints.syncLatest);

      if (res['success'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error syncing database: $e");
      return false;
    }
  }

  static Future<bool> toggleCloudSync(bool enable) async {
    try {
      final res = await ApiClient.post(
        ApiEndpoints.toggleBackup,
        {'enabled': enable},
      );

      if (res['success'] == true) {
        return true;
      }

      return false;
    } catch (e) {
      debugPrint("Error toggling backup: $e");
      return false;
    }
  }

  static Future<String?> takeManualBackupToDownloads() async {
    final res = await ApiClient.post(ApiEndpoints.manualBackup, {});
    final data = res['data'] as Map<String, dynamic>?;
    if (data == null) return null;

    final fileName = (data['fileName'] ?? 'backup.sql').toString();
    final b64 = (data['base64'] ?? '').toString();
    final bytes = base64Decode(b64);

    final downloads =
        Directory('${Platform.environment['USERPROFILE']}\\Downloads');
    final outPath = '${downloads.path}\\$fileName';
    await File(outPath).writeAsBytes(bytes, flush: true);
    return outPath;
  }

  static Future<void> restoreManualBackupFile(File sqlFile) async {
    final bytes = await sqlFile.readAsBytes();
    final b64 = base64Encode(bytes);
    await ApiClient.post(ApiEndpoints.restoreBackup, {
      'fileName': sqlFile.uri.pathSegments.isNotEmpty
          ? sqlFile.uri.pathSegments.last
          : 'backup.sql',
      'base64': b64,
    });
  }
}
