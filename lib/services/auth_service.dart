import 'dart:convert';

import 'package:unibite3/config/api_config.dart';
import 'package:unibite3/models/user_model.dart';
import 'package:unibite3/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Login
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final response = await ApiService.post(
      ApiConfig.login,
      {
        'email': email,
        'password': password,
      },
      needsAuth: false,
    );

    if (response['success']) {
      final token = response['data']['token'];
      final user = User.fromJson(response['data']['user']);

      // Save token and user data
      await ApiService.saveAuthToken(token);
      await _saveUserData(user);

      return {
        'success': true,
        'user': user,
        'token': token,
        'pending_approval': response['pending_approval'] ?? false,
      };
    }

    throw Exception(response['message'] ?? 'Login failed');
  }

  // Register
  static Future<Map<String, dynamic>> register(
      Map<String, dynamic> data) async {
    final response = await ApiService.post(
      ApiConfig.register,
      data,
      needsAuth: false,
    );

    if (response['success']) {
      final token = response['data']['token'];
      final user = User.fromJson(response['data']['user']);

      // Save token and user data
      await ApiService.saveAuthToken(token);
      await _saveUserData(user);

      return {
        'success': true,
        'user': user,
        'token': token,
        'pending_approval': response['pending_approval'] ?? false,
      };
    }

    throw Exception(response['message'] ?? 'Registration failed');
  }

  // Logout
  static Future<void> logout() async {
    try {
      await ApiService.post(ApiConfig.logout, {});
    } catch (e) {
      // Continue with local logout even if API call fails
    } finally {
      await ApiService.clearAuthToken();
      await _clearUserData();
    }
  }

  // Get Profile
  static Future<User> getProfile() async {
    final response = await ApiService.get(ApiConfig.profile);

    if (response['success']) {
      final user = User.fromJson(response['data']);
      await _saveUserData(user);
      return user;
    }

    throw Exception(response['message'] ?? 'Failed to fetch profile');
  }

  // Update FCM Token
  static Future<void> updateFcmToken(String fcmToken) async {
    try {
      await ApiService.post(ApiConfig.updateFcmToken, {
        'fcm_token': fcmToken,
      });
    } catch (e) {
      print('Failed to update FCM token: $e');
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await ApiService.getAuthToken();
    return token != null;
  }

  // Get saved user data
  static Future<User?> getSavedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user_data');
      if (userJson != null) {
        return User.fromJson(Map<String, dynamic>.from(
          jsonDecode(userJson) as Map,
        ));
      }
    } catch (e) {
      print('Error getting saved user: $e');
    }
    return null;
  }

  // Save user data locally
  static Future<void> _saveUserData(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user.toJson()));
    await prefs.setString('user_role', user.role);
  }

  // Clear user data
  static Future<void> _clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('user_role');
  }

  // Get user role
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  }
}
