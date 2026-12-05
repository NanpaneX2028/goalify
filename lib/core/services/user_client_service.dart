import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../services/auth_client_service.dart';
import '../services/storage_service.dart';
import '../../features/dashboard/models/dashboard_models.dart';

class UserClientService {
  static Future<void> syncUserProfile(
    UserProfile user,
    String? authToken, {
    StorageService? storageService,
  }) async {
    if (user.id.isEmpty || user.id == 'mock_user_1') return;

    final storage = storageService ?? await StorageService.init();
    final token = authToken ?? storage.getAuthToken();
    if (token == null || token.isEmpty) return;

    try {
      Future<http.Response> send(String bearer) => http.post(
            Uri.parse('${AppConfig.apiBaseUrl}/user/sync'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $bearer',
            },
            body: jsonEncode({
              'streakDays': user.streakDays,
              'bestStreakDays': user.bestStreakDays,
              'xpPoints': user.xpPoints,
              'level': user.level,
            }),
          ).timeout(const Duration(seconds: 8));

      var response = await send(token);
      if (response.statusCode == 401) {
        final newToken = await AuthClientService.refreshSession(storage);
        if (newToken != null) {
          response = await send(newToken);
        }
      }

      if (kDebugMode) {
        if (response.statusCode == 200) {
          debugPrint('✅ [USER SYNC] Stats synchronisées avec succès sur PostgreSQL');
        } else {
          debugPrint('⚠️ [USER SYNC FAIL] Status: ${response.statusCode}');
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [USER SYNC ERROR] $e');
    }
  }
}
