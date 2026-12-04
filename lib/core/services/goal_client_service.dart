import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../services/storage_service.dart';
import '../../features/dashboard/models/dashboard_models.dart';

class GoalClientService {
  static Future<void> syncGoalToServer({
    required String userId,
    required MainGoal goal,
    List<JourneyStep>? steps,
    String? authToken,
  }) async {
    if (userId.isEmpty || userId == 'mock_user_1') return;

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

  static Future<List<MainGoal>?> fetchUserGoalsFromServer({
    required String userId,
    String? authToken,
    StorageService? storageService,
  }) async {
    if (userId.isEmpty || userId == 'mock_user_1') return null;

    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/goals?userId=$userId'),
        headers: {
          'Content-Type': 'application/json',
          if (authToken != null) 'Authorization': 'Bearer $authToken',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final goalsJson = data['goals'] as List<dynamic>?;
        if (goalsJson != null) {
          final List<MainGoal> remoteGoals = [];
          for (final item in goalsJson) {
            final goalMap = item as Map<String, dynamic>;
            final mainGoal = MainGoal.fromJson(goalMap);
            remoteGoals.add(mainGoal);

            // Sauvegarder les étapes spécifiques de chaque objectif en local
            final stepsJson = goalMap['steps'] as List<dynamic>?;
            if (stepsJson != null && storageService != null) {
              final parsedSteps = stepsJson
                  .map((s) => JourneyStep.fromJson(s as Map<String, dynamic>))
                  .toList();
              if (parsedSteps.isNotEmpty) {
                await storageService.saveJourneyStepsForGoal(mainGoal.id, parsedSteps);
              }
            }
          }
          debugPrint('✅ [GOALS FETCHED] ${remoteGoals.length} objectifs & roadmaps synchronisés depuis PostgreSQL (Railway)');
          return remoteGoals;
        }
      }
    } catch (e) {
      debugPrint('⚠️ [GOALS FETCH ERROR] $e');
    }
    return null;
  }

  static Future<void> deleteGoalFromServer({
    required String userId,
    required String goalId,
    String? authToken,
  }) async {
    if (userId.isEmpty || goalId.isEmpty || userId == 'mock_user_1') return;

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
