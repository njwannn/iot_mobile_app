// lib/services/api_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiService {
  final AuthService _authService = AuthService();

  String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    }
    return 'http://10.0.2.2:3000';
  }

  Future<bool> hasToken() async {
    final token = await _authService.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final String token = decoded['access_token'];
      await _authService.saveToken(token);
    } else {
      throw Exception('Username atau Password salah');
    }
  }

  Future<void> logout() async {
    await _authService.logout();
  }

  Future<Map<String, String>> _authHeaders() async {
    final String? token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<Map<String, dynamic>>> fetchMobileDashboard() async {
    final response = await http.get(
      Uri.parse('$baseUrl/sensor/mobile/dashboard'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      if (decoded is List) {
        return decoded.cast<Map<String, dynamic>>();
      }
      if (decoded is Map<String, dynamic>) {
        return [decoded];
      }
      throw Exception('Format data BFF tidak sesuai');
    }

    if (response.statusCode == 401) {
      await _authService.logout();
      throw Exception('Sesi berakhir. Silakan login kembali.');
    }

    throw Exception(
      'Gagal memuat data dari BFF NestJS: ${response.statusCode}',
    );
  }

  Future<Map<String, dynamic>> fetchLightStatus() async {
    final response = await http.get(
      Uri.parse('$baseUrl/light-control/mobile'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }

    if (response.statusCode == 401) {
      await _authService.logout();
      throw Exception('Sesi berakhir. Silakan login kembali.');
    }

    throw Exception('Gagal memuat status lampu: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> toggleLight() async {
    final response = await http.post(
      Uri.parse('$baseUrl/light-control/toggle'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }

    if (response.statusCode == 401) {
      await _authService.logout();
      throw Exception('Sesi berakhir. Silakan login kembali.');
    }

    throw Exception('Gagal mengubah status lampu: ${response.statusCode}');
  }
}
