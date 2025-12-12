import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  // ⚠️ CHECK YOUR IP ADDRESS AGAIN via 'ipconfig'
  // It must match what you used for the Guard App.
  static const String baseUrl = 'http://10.198.38.208/SentryAfrica/public/api';

  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  ApiService() {
    _dio.options.baseUrl = baseUrl;

    // --- FIX: INCREASED TIMEOUTS ---
    _dio.options.connectTimeout = const Duration(seconds: 60); // Wait 60s
    _dio.options.receiveTimeout = const Duration(seconds: 60); // Wait 60s
    // -------------------------------

    _dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    _dio.options.validateStatus = (status) => true;
  }

  // --- 1. LOGIN (Phone & Password) ---
  Future<bool> login(String phone, String password) async {
    try {
      debugPrint("Attempting login to: $baseUrl/guardian/login");

      final response = await _dio.post(
        '/guardian/login',
        data: {'phone_number': phone, 'password': password},
      );

      debugPrint("SERVER RESPONSE: ${response.data}");

      if (response.statusCode == 200) {
        final token = response.data['token'];
        dynamic guardianData = response.data['guardian'];

        if (guardianData is List) {
          guardianData = guardianData.isNotEmpty ? guardianData[0] : {};
        }

        final Map<String, dynamic> finalGuardian = Map<String, dynamic>.from(
          guardianData,
        );
        final String name = finalGuardian['full_name'] ?? 'Guardian';

        if (token != null) {
          await _storage.write(key: 'auth_token', value: token);
          await _storage.write(key: 'guardian_name', value: name);
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint("Login Error: $e");
      return false;
    }
  }

  // --- 2. GET DETAILS ---
  Future<Map<String, dynamic>?> getGuardianDetails() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      if (token == null) return null;

      _dio.options.headers['Authorization'] = 'Bearer $token';

      final response = await _dio.get('/guardian/me');

      if (response.statusCode == 200) {
        return response.data['guardian'];
      }
      return null;
    } catch (e) {
      debugPrint("Error fetching details: $e");
      return null;
    }
  }

  // --- 3. CHANGE PASSWORD ---
  Future<String?> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      final token = await _storage.read(key: 'auth_token');
      if (token == null) return "Not authenticated";

      _dio.options.headers['Authorization'] = 'Bearer $token';

      final response = await _dio.post(
        '/guardian/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        return response.data['message'] ?? 'Failed to update password';
      }
    } catch (e) {
      return e.toString();
    }
  }

  // --- 4. GENERATE PICKUP CODE ---
  Future<String?> generatePickupCode() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      if (token == null) return null;

      _dio.options.headers['Authorization'] = 'Bearer $token';

      // Increased timeout specifically for this call if needed, though global setting should cover it
      final response = await _dio.post('/guardian/pickup-code');

      debugPrint(
        "CODE GEN RESPONSE: ${response.statusCode} - ${response.data}",
      );

      if (response.statusCode == 200) {
        return response.data['pickup_code'];
      }
      return null;
    } catch (e) {
      debugPrint("Error generating code: $e");
      return null;
    }
  }

  // --- 5. UTILS ---
  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }
}
