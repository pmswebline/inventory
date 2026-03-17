import '../../models/auth/permission_service.dart';
import '../api/api_client.dart';
import '../api/endpoints.dart';
import 'token_storage.dart';

class AuthService {
  static Future<bool> login(
      String username, String password, String roleNew) async {
    try {
      final res = await ApiClient.post(
        ApiEndpoints.login,
        {
          'username': username,
          'password': password,
          'role': roleNew,
        },
      );

      // Check API success
      if (res == null || res['success'] != true) {
        throw Exception(res?['message'] ?? "Login failed");
      }

      final token = res['token'];

      if (token == null) {
        throw Exception("Token not received from server");
      }

      final user = res['user'] ?? {};

      final role = user['role'] ?? '';

      final permissions = List<String>.from(user['permissions'] ?? <String>[]);

      // Initialize permission system
      PermissionService.init(
        role: role,
        permissions: permissions,
      );

      // Save session
      await TokenStorage.save(token);
      await TokenStorage.saveRole(role);
      await TokenStorage.savePermissions(permissions);
      await TokenStorage.saveUser(user);

      return true;
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  static Future<void> logout() async {
    await TokenStorage.clear();
  }
}
