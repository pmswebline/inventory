import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';

class DamageController extends ChangeNotifier {
  bool loading = false;

  Future<Map<String, dynamic>> getNextDamageNo() async {
    final res = await ApiClient.get('/api/inventory/damage/next-no');
    return res['data'];
  }

  Future<double> getAvailableStock(String itemCode) async {
    final res = await ApiClient.get('/api/inventory/issue/stock/$itemCode');

    return double.parse(res['qty'].toString());
  }

  Future<void> createDamage(Map<String, dynamic> payload) async {
    loading = true;
    notifyListeners();

    await ApiClient.post('/api/inventory/damage', payload);

    loading = false;
    notifyListeners();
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
    final res = await ApiClient.get('/api/inventory/damage/approvals/list$query');
    return res['data'];
  }

  Future<void> updateApproval(int id, String status) async {
    await ApiClient.put(
      '/api/inventory/damage/$id/approve',
      {'approval_status': status},
    );
  }
}
