import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';

class OutletController {
  Future<OutletCheckResult> outletExists() async {
    try {
      final res = await ApiClient.get(ApiEndpoints.checkOutlet);
      if (res['success'] == true) {
        return OutletCheckResult(
          exists: res['exists'] == true,
          outletId: res['data']?['outlet_id'] ?? 0,
        );
      }

      return OutletCheckResult(exists: false, outletId: 0);
    } catch (e) {
      return OutletCheckResult(exists: false, outletId: 0);
    }
  }

  Future<Map<String, dynamic>> createOutlet(Map<String, dynamic> data) async {
    final response = await ApiClient.post(ApiEndpoints.createOutlet, data);
    return response;
  }
}

class OutletCheckResult {
  final bool exists;
  final int outletId;

  OutletCheckResult({
    required this.exists,
    required this.outletId,
  });
}
