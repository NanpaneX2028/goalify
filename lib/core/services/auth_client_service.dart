import 'dart:async';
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
    final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/login');
    final startTime = DateTime.now();
    debugPrint('🌐 [AUTH LOGIN START] Calling POST $url at $startTime');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      final duration = DateTime.now().difference(startTime).inMilliseconds;
      debugPrint('✅ [AUTH LOGIN RESPONSE] Status: ${response.statusCode} in ${duration}ms');
      debugPrint('📄 [AUTH LOGIN BODY] ${response.body}');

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
    } on TimeoutException catch (e, stack) {
      final duration = DateTime.now().difference(startTime).inMilliseconds;
      debugPrint('❌ [AUTH LOGIN TIMEOUT] Request timed out after ${duration}ms');
      debugPrint('📌 StackTrace: $stack');
      throw Exception('Délai d\'attente dépassé (15s). Le serveur ne répond pas.');
    } catch (e, stack) {
      final duration = DateTime.now().difference(startTime).inMilliseconds;
      debugPrint('❌ [AUTH LOGIN ERROR] Failed after ${duration}ms: $e');
      debugPrint('📌 StackTrace: $stack');
      rethrow;
    }
  }

  static Future<AuthResult> register(String name, String email, String password) async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/register');
    final startTime = DateTime.now();
    debugPrint('🌐 [AUTH REGISTER START] Calling POST $url at $startTime');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      final duration = DateTime.now().difference(startTime).inMilliseconds;
      debugPrint('✅ [AUTH REGISTER RESPONSE] Status: ${response.statusCode} in ${duration}ms');
      debugPrint('📄 [AUTH REGISTER BODY] ${response.body}');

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
    } on TimeoutException catch (e, stack) {
      final duration = DateTime.now().difference(startTime).inMilliseconds;
      debugPrint('❌ [AUTH REGISTER TIMEOUT] Request timed out after ${duration}ms');
      debugPrint('📌 StackTrace: $stack');
      throw Exception('Délai d\'attente dépassé (15s). Le serveur ne répond pas.');
    } catch (e, stack) {
      final duration = DateTime.now().difference(startTime).inMilliseconds;
      debugPrint('❌ [AUTH REGISTER ERROR] Failed after ${duration}ms: $e');
      debugPrint('📌 StackTrace: $stack');
      rethrow;
    }
  }
}
