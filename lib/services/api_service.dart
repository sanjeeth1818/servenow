import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

class ApiService {
  // Use 10.0.2.2 for Android emulator, localhost for iOS/web
  static String get baseUrl {
    // For web, always use localhost
    if (kIsWeb) {
      return 'http://localhost/servenow/backend/api';
    }
    
    // For Android mobile/emulator, use special address
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/servenow/backend/api';
    }
    
    // For iOS and other platforms
    return 'http://localhost/servenow/backend/api';
  }

  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    try {
      // Add .php extension if not present
      if (!endpoint.endsWith('.php') && !endpoint.contains('.php?')) {
        endpoint = '$endpoint.php';
      }

      final url = '$baseUrl/$endpoint';
      print('POST Request to: $url');
      print('Request data: ${jsonEncode(data)}');

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      // Accept 2xx status codes (200 OK, 201 Created, etc.) as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('API Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> get(String endpoint, {Map<String, String>? params}) async {
    try {
      // Add .php extension if not present
      if (!endpoint.endsWith('.php') && !endpoint.contains('.php?')) {
        endpoint = '$endpoint.php';
      }

      var url = '$baseUrl/$endpoint';
      
      // Parse URL and add query parameters
      var uri = Uri.parse(url);
      if (params != null && params.isNotEmpty) {
        uri = uri.replace(queryParameters: params);
      }

      print('GET Request to: $uri');

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      // Accept 2xx status codes (200 OK, 201 Created, etc.) as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('API Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    try {
      // Add .php extension if not present
      if (!endpoint.endsWith('.php') && !endpoint.contains('.php?')) {
        endpoint = '$endpoint.php';
      }

      final url = '$baseUrl/$endpoint';
      print('PUT Request to: $url');
      print('Request data: ${jsonEncode(data)}');

      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      // Accept 2xx status codes (200 OK, 201 Created, etc.) as success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('API Error: $e');
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }
}

