import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../models/inventory/numbering_setting_model.dart';

class NumberingSettingsController extends ChangeNotifier {
  bool loading = false;
  List<NumberingSetting> list = [];

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      final res = await ApiClient.get(ApiEndpoints.numberingSettings);
      list = (res['data'] as List)
          .map((e) => NumberingSetting.fromJson(e))
          .toList();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> save(List<NumberingSetting> settings) async {
    loading = true;
    notifyListeners();
    try {
      await ApiClient.post(
        ApiEndpoints.numberingSettings,
        settings.map((e) => e.toJson()).toList(),
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  NumberingSetting? getByModule(String module) {
    try {
      return list.firstWhere((e) => e.module == module);
    } catch (_) {
      return null;
    }
  }

  Future<String> getNextPoNo(DateTime date) async {
    try {
      final res = await ApiClient.get(
        '${ApiEndpoints.numberingSettings}/next?module=PO&date=${date.toIso8601String()}',
      );
      return res['data']['number'];
    } catch (e) {
      showErrorSnackbar(e.toString());
      return "0";
    }
  }
}
