import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../models/inventory/item_model.dart';

class ItemController extends ChangeNotifier {
  bool loading = false;
  List<Item> list = [];

  Future<void> load({String q = ''}) async {
    loading = true;
    notifyListeners();

    final res = await ApiClient.get(
      '${ApiEndpoints.items}?q=$q',
    );

    list = (res['data'] as List).map((e) => Item.fromJson(e)).toList();

    loading = false;
    notifyListeners();
  }

  Future<String> getNextCode() async {
    final res = await ApiClient.get('/api/inventory/items/next-code');
    return res['data'];
  }

  Future<void> create(Item payload) async {
    loading = true;
    notifyListeners();

    await ApiClient.post(ApiEndpoints.items, payload.toJson());
    await load();
  }

  Future<void> update(int id, Item payload) async {
    loading = true;
    notifyListeners();

    await ApiClient.put(
      '${ApiEndpoints.items}/$id',
      payload.toJson(),
    );

    await load();
  }

  Future<void> delete(int id) async {
    loading = true;
    notifyListeners();

    await ApiClient.delete('${ApiEndpoints.items}/$id');
    await load();
  }
}
