import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth/token_storage.dart';
import '../config/app_config.dart';

class ApiClient {
  // ---------------- COMMON HEADERS ----------------
  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.read();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ---------------- GET ----------------
  static Future<dynamic> get(String path) async {
    final response = await http.get(
      Uri.parse(AppConfig.baseUrl + path),
      headers: await _headers(),
    );
    return _handleResponse(response);
  }

  // ---------------- POST ----------------
  static Future<dynamic> post(String path, dynamic body) async {
    final response = await http.post(
      Uri.parse(AppConfig.baseUrl + path),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // ---------------- PUT ----------------
  static Future<dynamic> put(String path, Map body) async {
    final response = await http.put(
      Uri.parse(AppConfig.baseUrl + path),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // ---------------- DELETE ----------------
  static Future<dynamic> delete(String path) async {
    final response = await http.delete(
      Uri.parse(AppConfig.baseUrl + path),
      headers: await _headers(),
    );
    return _handleResponse(response);
  }

  // ---------------- RESPONSE HANDLER ----------------
  static dynamic _handleResponse(http.Response response) {
    if (response.body.isEmpty) {
      throw Exception('Empty server response');
    }

    final data = jsonDecode(response.body);

    if (response.statusCode >= 400 || data['success'] == false) {
      throw Exception(data['error'] ?? data['message'] ?? "Api Error");
    }

    return data;
  } 
}
