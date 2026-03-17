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
}
