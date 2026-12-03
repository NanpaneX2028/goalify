import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../../features/dashboard/models/dashboard_models.dart';

class GoalClientService {
  static Future<void> syncGoalToServer({
    required String userId,
    required MainGoal goal,
    List<JourneyStep>? steps,
    String? authToken,
  }) async {
    if (userId.isEmpty) return;

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/goals/sync'),
        headers: {
          'Content-Type': 'application/json',
          if (authToken != null) 'Authorization': 'Bearer $authToken',
        },
        body: jsonEncode({
          'userId': userId,
          'goal': goal.toJson(),
          'steps': steps?.map((s) => s.toJson()).toList(),
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('✅ [GOAL SYNC] Objectif & Jalons synchronisés sur PostgreSQL (Railway)');
      } else {
        debugPrint('⚠️ [GOAL SYNC FAIL] Status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('⚠️ [GOAL SYNC ERROR] $e');
    }
  }

  static Future<void> deleteGoalFromServer({
    required String userId,
    required String goalId,
    String? authToken,
  }) async {
    if (userId.isEmpty || goalId.isEmpty) return;

    try {
      final response = await http.delete(
        Uri.parse('${AppConfig.apiBaseUrl}/goals/$goalId'),
        headers: {
          'Content-Type': 'application/json',
          if (authToken != null) 'Authorization': 'Bearer $authToken',
        },
        body: jsonEncode({'userId': userId}),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        debugPrint('✅ [GOAL DELETE] Objectif supprimé de PostgreSQL (Railway)');
      }
    } catch (e) {
      debugPrint('⚠️ [GOAL DELETE ERROR] $e');
    }
  }
}
