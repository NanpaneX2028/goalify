import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../../features/dashboard/models/dashboard_models.dart';
import 'storage_service.dart';

class AuthResult {
  final UserProfile user;
  final String token;
  final String? refreshToken;

  AuthResult({required this.user, required this.token, this.refreshToken});
}

class AuthClientService {
  static Completer<String?>? _refreshCompleter;

  static Future<AuthResult> login(String email, String password, {bool isEn = false}) async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/login');
    final startTime = DateTime.now();
    if (kDebugMode) {
      debugPrint('🌐 [AUTH LOGIN START] POST /auth/login');
    }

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
      if (kDebugMode) {
        debugPrint('✅ [AUTH LOGIN RESPONSE] Status: ${response.statusCode} in ${duration}ms');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final userJson = data['user'] as Map<String, dynamic>;
        final tokens = data['tokens'] as Map<String, dynamic>;
        final accessToken = tokens['accessToken'] as String;
        final refreshToken = tokens['refreshToken'] as String?;

        return AuthResult(
          user: UserProfile.fromJson(userJson),
          token: accessToken,
          refreshToken: refreshToken,
        );
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? (isEn ? 'Sign-in failed' : 'Échec de la connexion'));
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('❌ [AUTH LOGIN TIMEOUT]');
      }
      throw Exception(isEn ? 'Request timed out (15s). The server is not responding.' : 'Délai d\'attente dépassé (15s). Le serveur ne répond pas.');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ [AUTH LOGIN ERROR] $e');
      }
      rethrow;
    }
  }

  static Future<AuthResult> register(String name, String email, String password, {bool isEn = false}) async {
    final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/register');
    final startTime = DateTime.now();
    if (kDebugMode) {
      debugPrint('🌐 [AUTH REGISTER START] POST /auth/register');
    }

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
      if (kDebugMode) {
        debugPrint('✅ [AUTH REGISTER RESPONSE] Status: ${response.statusCode} in ${duration}ms');
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final userJson = data['user'] as Map<String, dynamic>;
        final tokens = data['tokens'] as Map<String, dynamic>;
        final accessToken = tokens['accessToken'] as String;
        final refreshToken = tokens['refreshToken'] as String?;

        return AuthResult(
          user: UserProfile.fromJson(userJson),
          token: accessToken,
          refreshToken: refreshToken,
        );
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? (isEn ? 'Registration failed' : 'Échec de l\'inscription'));
      }
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('❌ [AUTH REGISTER TIMEOUT]');
      }
      throw Exception(isEn ? 'Request timed out (15s). The server is not responding.' : 'Délai d\'attente dépassé (15s). Le serveur ne répond pas.');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ [AUTH REGISTER ERROR] $e');
      }
      rethrow;
    }
  }

  static Future<String?> refreshSession(StorageService storage) async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final refreshToken = storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final tokens = data['tokens'] as Map<String, dynamic>;
        final newAccessToken = tokens['accessToken'] as String?;
        final newRefreshToken = tokens['refreshToken'] as String?;

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await storage.saveAuthTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken ?? refreshToken,
          );
          completer.complete(newAccessToken);
          return newAccessToken;
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        await storage.clearAuthToken();
      }
      completer.complete(null);
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ [AUTH REFRESH ERROR] $e');
      }
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  static Future<void> logout(StorageService storage) async {
    final refreshToken = storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return;

    try {
      await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/auth/logout'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      ).timeout(const Duration(seconds: 5));
    } catch (_) {
      // Déconnexion locale poursuivie même hors ligne
    }
  }
}
