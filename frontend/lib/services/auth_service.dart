import 'dart:convert';
import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final response = await _api.post('auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'role': role,
    });

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      await _api.saveToken(data['data']['token']);
      return data['data']['user'];
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Registration failed');
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post('auth/login', {
      'email': email,
      'password': password,
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await _api.saveToken(data['data']['token']);
      return data['data']['user'];
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Login failed');
    }
  }

  Future<void> logout() async {
    try {
      await _api.post('auth/logout', {});
    } catch (e) {
      // Continue with logout even if API call fails
    }
    await _api.clearToken();
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _api.get('auth/me');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Failed to get user');
    }
  }
}
