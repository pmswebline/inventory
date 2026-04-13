import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../models/inventory/grn_item_model.dart';

class SupplierReturnController extends ChangeNotifier {
  bool loading = false;

  List<Map<String, dynamic>> grns = [];
  List<GrnItem> grnItems = [];

  Future<void> loadGrns(String date) async {
    loading = true;
    notifyListeners();

    final res = await ApiClient.get(
      '${ApiEndpoints.supplierReturns}/grns?date=$date',
    );

    grns = List<Map<String, dynamic>>.from(res['data']);

    loading = false;
    notifyListeners();
  }

  Future<void> loadGrnItems(int grnId) async {
    loading = true;
    notifyListeners();

    final res = await ApiClient.get(
      '${ApiEndpoints.supplierReturns}/grn-items/$grnId',
    );

    grnItems = (res['data'] as List).map((e) => GrnItem.fromJson(e)).toList();

    loading = false;
    notifyListeners();
  }

  Future<double> getReturnedQty(int grnItemId) async {
    final res = await ApiClient.get(
        '${ApiEndpoints.supplierReturns}/returned-sum/$grnItemId');

    final value = res['data']?['returned_qty'];
    if (value == null) return 0.0;
    return (value as num).toDouble();
  }

  Future<void> saveReturn({
    required int grnId,
    required String returnDate,
    required List items,
  }) async {
    await ApiClient.post(
      ApiEndpoints.supplierReturns,
      {
        'grn_id': grnId,
        'return_date': returnDate,
        'items': items,
      },
    );
  }
}
