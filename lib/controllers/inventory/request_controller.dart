import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../models/inventory/item_model.dart';
import '../../models/inventory/stock_location_model.dart';

class RequestController extends ChangeNotifier {
  bool loading = false;

  List<Item> items = [];
  List<StockLocationdata> departments = [];

  Future<void> loadInitialData() async {
    loading = true;
    notifyListeners();

    final itemRes = await ApiClient.get('/api/inventory/items');
    items = (itemRes['data'] as List).map((e) => Item.fromJson(e)).toList();

    final deptRes = await ApiClient.get('/api/inventory/issue/departments');
    departments = (deptRes['data'] as List)
        .map((e) => StockLocationdata.fromJson(e))
        .toList();

    loading = false;
    notifyListeners();
  }

  Future<String> getNextRequestNo() async {
    final res = await ApiClient.get('/api/inventory/requests/next-no');
    return res['data'];
  }

  Future<double> getAvailableStock(String itemCode) async {
    final res = await ApiClient.get('/api/inventory/issue/stock/$itemCode');

    return double.parse(res['qty'].toString());
  }

  Future<void> createRequest(Map<String, dynamic> payload) async {
    await ApiClient.post('/api/inventory/requests', payload);
  }

  Future<List<dynamic>> list() async {
    final res = await ApiClient.get('/api/inventory/requests');
    return res['data'];
  }

  Future<dynamic> getById(int id) async {
    final res = await ApiClient.get('/api/inventory/requests/$id');
    return res['data'];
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
    final res = await ApiClient.get('/api/inventory/requests/approvals/list$query');
    return res['data'];
  }

  Future<void> updateApproval(int id, String status) async {
    await ApiClient.put(
      '/api/inventory/requests/$id/approve',
      {'approval_status': status},
    );
  }
}
