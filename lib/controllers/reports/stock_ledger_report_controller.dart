import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../models/reports/stock_ledger_model.dart';

class StockLedgerReportController extends ChangeNotifier {
  bool loading = false;
  List<StockLedgerModel> data = [];

  DateTime fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime toDate = DateTime.now();
  String search = '';

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      final res = await ApiClient.get(
        '${ApiEndpoints.stockLedgerReport}'
        '?from_date=${DateFormat('yyyy-MM-dd').format(fromDate)}'
        '&to_date=${DateFormat('yyyy-MM-dd').format(toDate)}'
        '&search=$search',
      );
      data = (res['data'] as List)
          .map((e) => StockLedgerModel.fromJson(e))
          .toList();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

