import 'dart:convert';

import 'package:http/http.dart' as http;

Future<bool> checkServer() async {
  try {
    final response = await http
        .get(Uri.parse('http://127.0.0.1:3000/health'))
        .timeout(const Duration(seconds: 3));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["status"] == "RUNNING";
    }
  } catch (_) {}

  return false;
}
