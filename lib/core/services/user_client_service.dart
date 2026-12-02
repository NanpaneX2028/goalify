import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../../features/dashboard/models/dashboard_models.dart';

class UserClientService {
  static Future<void> syncUserProfile(UserProfile user, String? authToken) async {
    if (user.id.isEmpty) return;

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/user/sync'),
        headers: {
          'Content-Type': 'application/json',
          if (authToken != null) 'Authorization': 'Bearer $authToken',
        },
        body: jsonEncode({
          'userId': user.id,
          'streakDays': user.streakDays,
          'bestStreakDays': user.bestStreakDays,
          'xpPoints': user.xpPoints,
          'level': user.level,
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        debugPrint('✅ [USER SYNC] Stats synchronisées avec succès sur PostgreSQL (Railway)');
      } else {
        debugPrint('⚠️ [USER SYNC FAIL] Status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('⚠️ [USER SYNC ERROR] $e');
    }
  }
}
