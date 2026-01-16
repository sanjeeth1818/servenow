import 'package:servenow/models/user_model.dart';
import 'package:servenow/models/service_provider_model.dart';
import 'package:servenow/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AuthService {
  static const String _userKey = 'user_data';
  static const String _userTypeKey = 'user_type';
  static const String _tokenKey = 'auth_token';

  // Login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String userType,
  }) async {
    final response = await ApiService.post('auth/login', {
      'email': email,
      'password': password,
      'user_type': userType,
    });

    if (response['success'] == true) {
      // Save user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(response['data']['user']));
      await prefs.setString(_userTypeKey, response['data']['user_type']);
      await prefs.setString(_tokenKey, response['data']['token']);
    }

    return response;
  }

  // Register
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String userType,
    String? phone,
    String? address,
    double? latitude,
    double? longitude,
    String? serviceCategory,
    int? experienceYears,
    String? skills,
    String? description,
    double? hourlyRate,
  }) async {
    final data = {
      'name': name,
      'email': email,
      'password': password,
      'user_type': userType,
      'phone': phone,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };

    if (userType == 'provider') {
      data['service_category'] = serviceCategory ?? '';
      data['experience_years'] = experienceYears ?? 0;
      data['skills'] = skills;
      data['description'] = description;
      data['hourly_rate'] = hourlyRate ?? 0;
    }

    return await ApiService.post('auth/register', data);
  }

  // Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_userTypeKey);
    await prefs.remove(_tokenKey);
  }

  // Check if logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userKey);
  }

  // Get current user
  static Future<dynamic> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    final userType = prefs.getString(_userTypeKey);

    if (userJson != null && userType != null) {
      final userData = jsonDecode(userJson);
      if (userType == 'user') {
        return UserModel.fromJson(userData);
      } else {
        return ServiceProviderModel.fromJson(userData);
      }
    }
    return null;
  }

  // Get user type
  static Future<String?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userTypeKey);
  }

  // Update stored user data
  static Future<void> updateStoredUser(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userData));
  }
}

