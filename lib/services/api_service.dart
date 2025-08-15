// lib/services/api_service.dart
import 'dart:async'; // <-- for TimeoutException
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiService {
  ApiService._();

  // IMPORTANT: use 127.0.0.1 for local dev; on Android emulator use 10.0.2.2
  static const String baseUrl = 'https://restaurantshub.nl/api';

  static final instance = ApiService._();

  final _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> sellerLogin({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/seller/login');

    try {
      final res = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 20));

      final body = res.body.isEmpty ? '{}' : res.body;
      final data = jsonDecode(body);

      if (res.statusCode == 200 && data['success'] == true) {
        final token = data['token'] as String;
        await _storage.write(key: 'seller_token', value: token);
        return {'ok': true, 'data': data};
      }

      return {
        'ok': false,
        'message': (data is Map && data['message'] != null)
            ? data['message'].toString()
            : 'Login failed (HTTP ${res.statusCode}).',
      };
    } on TimeoutException {
      return {'ok': false, 'message': 'Request timed out.'};
    } on http.ClientException catch (e) {
      return {'ok': false, 'message': 'Client error: ${e.message}'};
    } catch (e) {
      return {'ok': false, 'message': 'Unexpected error: $e'};
    }
  }

  Future<void> sellerLogout() async {
    final token = await _storage.read(key: 'seller_token');
    if (token == null) return;

    try {
      final uri = Uri.parse('$baseUrl/seller/logout');
      await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));
    } catch (_) {
      // ignore – we clear token locally anyway
    }
    await _storage.delete(key: 'seller_token');
  }

  Future<String?> getToken() => _storage.read(key: 'seller_token');
}
