import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart'; // Required for kIsWeb

class ApiService {
  // Automatically switches URL based on where the app is running
  static String get baseUrl {
    if (kIsWeb) {
      return "http://localhost:3000"; // For Chrome Web
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return "http://10.0.2.2:3000"; // For Android Emulator
    } else {
      return "http://localhost:3000"; // For iOS Simulator / Desktop
    }
  }

  // POST method for Login and Register
  static Future<dynamic> post(String path, Map<String, dynamic> body, {String? token}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception("Connection failed: $e");
    }
  }

  // GET method for fetching Todos
  static Future<dynamic> get(String path, {String? token}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$path'),
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception("Connection failed: $e");
    }
  }
  // PUT method for updating
  static Future<dynamic> put(String path, Map<String, dynamic> body, {String? token}) async {
    final response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  // DELETE method
  static Future<dynamic> delete(String path, {String? token}) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$path'),
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return _handleResponse(response);
  }

  // Centralized response handling
  static dynamic _handleResponse(http.Response response) {
    // Check if the response is JSON (prevents the HTML "Unexpected token <" error)
    final isJson = response.headers['content-type']?.contains('application/json') ?? false;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return isJson ? jsonDecode(response.body) : response.body;
    } else {
      // If the server sends an error (401, 404, 500), we throw an exception with the body
      String errorMessage = "Error ${response.statusCode}";
      if (isJson) {
        final body = jsonDecode(response.body);
        errorMessage = body['message'] ?? errorMessage;
      }
      throw Exception(errorMessage);
    }
  }
}