import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../models/inventory/purchase_order_model.dart';

class PurchaseOrderController {
  /// CREATE PO
  Future<void> create(PurchaseOrder po) async {
    await ApiClient.post(
      ApiEndpoints.purchaseOrders,
      po.toJson(),
    );
  }

  /// LIST PO
  Future<List<dynamic>> list() async {
    final res = await ApiClient.get(ApiEndpoints.purchaseOrders);
    return res['data'];
  }

  /// GET PO BY ID
  Future<dynamic> getById(int id) async {
    final res = await ApiClient.get('${ApiEndpoints.purchaseOrders}/$id');
    return res['data'];
  }

  /// UPDATE PO (ONLY IF OPEN)
  Future<void> update(int id, Map<String, dynamic> payload) async {
    await ApiClient.put(
      '${ApiEndpoints.purchaseOrders}/$id',
      payload,
    );
  }

  /// CLOSE PO
  Future<void> close(int id) async {
    await ApiClient.post(
      '${ApiEndpoints.purchaseOrders}/$id/close',
      {},
    );
  }

  Future<List<dynamic>> listApprovals({
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final params = <String>[];
    if (status != null && status.isNotEmpty) {
      params.add('status=$status');
    }
    if (fromDate != null && toDate != null) {
      params.add('from_date=${fromDate.toIso8601String()}');
      params.add('to_date=${toDate.toIso8601String()}');
    }
    final query = params.isEmpty ? '' : '?${params.join('&')}';
    final res =
        await ApiClient.get('${ApiEndpoints.purchaseOrders}/approvals/list$query');
    return res['data'];
  }

  Future<void> updateApproval(int id, String status) async {
    await ApiClient.put(
      '${ApiEndpoints.purchaseOrders}/$id/approve',
      {'approval_status': status},
    );
  }
}
