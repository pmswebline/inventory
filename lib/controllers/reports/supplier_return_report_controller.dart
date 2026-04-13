import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../models/reports/supplier_return_report_model.dart';

class SupplierReturnReportController extends ChangeNotifier {
  bool loading = false;
  List<SupplierReturnReportItem> items = [];

  DateTime? fromDate;
  DateTime? toDate;
  String search = '';

  Future<void> load() async {
    if (fromDate == null || toDate == null) return;

    loading = true;
    notifyListeners();

    final res = await ApiClient.get(
      '${ApiEndpoints.supplierReturnReport}?from_date=${fromDate!.toIso8601String()}'
      '&to_date=${toDate!.toIso8601String()}'
      '&search=$search',
    );

    items = (res['data'] as List)
        .map((e) => SupplierReturnReportItem.fromJson(e))
        .toList();

    loading = false;
    notifyListeners();
  }
}
