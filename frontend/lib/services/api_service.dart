import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // For Android Emulator: use 10.0.2.2
  // For iOS Simulator/Physical device/Chrome: use localhost or your computer's IP
  static const String baseUrl = 'http://localhost:8000/api';
  String? _token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<http.Response> get(String endpoint) async {
    await loadToken();
    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    await loadToken();
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    await loadToken();
    final response = await http.put(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<http.Response> delete(String endpoint) async {
    await loadToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  http.Response _handleResponse(http.Response response) {
    if (response.statusCode == 401) {
      clearToken();
      throw Exception('Session expired. Please login again.');
    }

    if (response.statusCode == 422) {
      final errors = jsonDecode(response.body);
      final errorMessage = errors['message'] ?? 'Validation failed';
      throw Exception(errorMessage);
    }

    if (response.statusCode >= 400 && response.statusCode < 500) {
      final errors = jsonDecode(response.body);
      final errorMessage = errors['message'] ?? 'Request failed';
      throw Exception(errorMessage);
    }

    if (response.statusCode >= 500) {
      throw Exception('Server error. Please try again later.');
    }

    return response;
  }
}
