import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';

class RecoveryController {
  Future<RecoveryVerifyResult> verifyOutlet(String outletCode) async {
    try {
      final res = await ApiClient.post(ApiEndpoints.verifyRecovery, {
        'outletCode': outletCode,
      });

      if (res['success'] == true) {
        return RecoveryVerifyResult(
          success: true,
          message: res['message'] ?? 'Backup found!',
          folderId: res['folderId'],
          clientData: res['clientData'] != null
              ? Map<String, dynamic>.from(res['clientData'])
              : null,
        );
      }

      return RecoveryVerifyResult(
        success: false,
        message: res['message'] ?? 'Verification failed.',
      );
    } catch (e) {
      return RecoveryVerifyResult(
        success: false,
        message: e.toString().replaceAll("Exception: ", ""),
      );
    }
  }

  Future<void> executeRecovery(
      String folderId, Map<String, dynamic> clientData) async {
    await ApiClient.post(ApiEndpoints.executeRecovery, {
      'folderId': folderId,
      'clientData': clientData,
    });
  }
}

class RecoveryVerifyResult {
  final bool success;
  final String message;
  final String? folderId;
  final Map<String, dynamic>? clientData;

  RecoveryVerifyResult({
    required this.success,
    required this.message,
    this.folderId,
    this.clientData,
  });
}
