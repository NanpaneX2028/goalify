import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../../features/dashboard/models/dashboard_models.dart';

class AuthResult {
  final UserProfile user;
  final String token;

  AuthResult({required this.user, required this.token});
}

class AuthClientService {
  static Future<AuthResult> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final userJson = data['user'] as Map<String, dynamic>;
      final tokens = data['tokens'] as Map<String, dynamic>;
      final accessToken = tokens['accessToken'] as String;

      return AuthResult(
        user: UserProfile.fromJson(userJson),
        token: accessToken,
      );
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Échec de la connexion');
    }
  }

  static Future<AuthResult> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      }),
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final userJson = data['user'] as Map<String, dynamic>;
      final tokens = data['tokens'] as Map<String, dynamic>;
      final accessToken = tokens['accessToken'] as String;

      return AuthResult(
        user: UserProfile.fromJson(userJson),
        token: accessToken,
      );
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Échec de l\'inscription');
    }
  }
}
