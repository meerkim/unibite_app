import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:unibite3/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Generic GET Request
  static Future<Map<String, dynamic>> get(String endpoint,
      {bool needsAuth = true}) async {
    try {
      String? token;
      if (needsAuth) {
        token = await _getToken();
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: ApiConfig.headers(token),
      );

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Generic POST Request
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool needsAuth = true,
  }) async {
    try {
      String? token;
      if (needsAuth) {
        token = await _getToken();
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Generic PUT Request
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool needsAuth = true,
  }) async {
    try {
      String? token;
      if (needsAuth) {
        token = await _getToken();
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Generic DELETE Request
  static Future<Map<String, dynamic>> delete(String endpoint,
      {bool needsAuth = true}) async {
    try {
      String? token;
      if (needsAuth) {
        token = await _getToken();
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: ApiConfig.headers(token),
      );

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Multipart Request (for file uploads)
  static Future<Map<String, dynamic>> multipart(
    String endpoint,
    Map<String, String> fields,
    Map<String, File> files, {
    bool needsAuth = true,
  }) async {
    try {
      String? token;
      if (needsAuth) {
        token = await _getToken();
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      );

      // Add headers
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.headers['Accept'] = 'application/json';

      // Add fields
      request.fields.addAll(fields);

      // Add files
      for (var entry in files.entries) {
        request.files.add(
          await http.MultipartFile.fromPath(entry.key, entry.value.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Handle API Response
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final Map<String, dynamic> data = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else if (response.statusCode == 401) {
      _removeToken();
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 403) {
      throw Exception(data['message'] ?? 'Access forbidden');
    } else if (response.statusCode == 422) {
      // Validation errors
      final errors = data['errors'] as Map<String, dynamic>?;
      if (errors != null) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          throw Exception(firstError[0]);
        }
      }
      throw Exception(data['message'] ?? 'Validation failed');
    } else {
      throw Exception(data['message'] ?? 'Something went wrong');
    }
  }

  // Save token after login
  static Future<void> saveAuthToken(String token) async {
    await _saveToken(token);
  }

  // Clear token on logout
  static Future<void> clearAuthToken() async {
    await _removeToken();
  }

  // Get current token
  static Future<String?> getAuthToken() async {
    return await _getToken();
  }
}
