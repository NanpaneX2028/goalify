import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../services/auth_client_service.dart';
import '../services/storage_service.dart';
import '../../features/dashboard/models/dashboard_models.dart';

class GoalClientService {
  static Future<void> syncGoalToServer({
    required String userId,
    required MainGoal goal,
    List<JourneyStep>? steps,
    String? authToken,
    StorageService? storageService,
  }) async {
    if (userId.isEmpty || userId == 'mock_user_1') return;

    final storage = storageService ?? await StorageService.init();
    var token = authToken ?? storage.getAuthToken();
    if (token == null || token.isEmpty) return;

    try {
      Future<http.Response> send(String bearer) => http.post(
            Uri.parse('${AppConfig.apiBaseUrl}/goals/sync'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $bearer',
            },
            body: jsonEncode({
              'goal': goal.toJson(),
              'steps': steps?.map((s) => s.toJson()).toList(),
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
        if (response.statusCode == 201 || response.statusCode == 200) {
          debugPrint('✅ [GOAL SYNC] Objectif & Jalons synchronisés sur PostgreSQL');
        } else {
          debugPrint('⚠️ [GOAL SYNC FAIL] Status: ${response.statusCode}');
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [GOAL SYNC ERROR] $e');
    }
  }

  static Future<List<MainGoal>?> fetchUserGoalsFromServer({
    required String userId,
    String? authToken,
    StorageService? storageService,
  }) async {
    if (userId.isEmpty || userId == 'mock_user_1') return null;

    final storage = storageService ?? await StorageService.init();
    var token = authToken ?? storage.getAuthToken();
    if (token == null || token.isEmpty) return null;

    try {
      Future<http.Response> send(String bearer) => http.get(
            Uri.parse('${AppConfig.apiBaseUrl}/goals'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $bearer',
            },
          ).timeout(const Duration(seconds: 10));

      var response = await send(token);
      if (response.statusCode == 401) {
        final newToken = await AuthClientService.refreshSession(storage);
        if (newToken != null) {
          response = await send(newToken);
        }
      }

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
            if (stepsJson != null) {
              final parsedSteps = stepsJson
                  .map((s) => JourneyStep.fromJson(s as Map<String, dynamic>))
                  .toList();
              if (parsedSteps.isNotEmpty) {
                await storage.saveJourneyStepsForGoal(mainGoal.id, parsedSteps);
              }
            }
          }
          if (kDebugMode) {
            debugPrint('✅ [GOALS FETCHED] ${remoteGoals.length} objectifs synchronisés');
          }
          return remoteGoals;
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [GOALS FETCH ERROR] $e');
    }
    return null;
  }

  static Future<void> deleteGoalFromServer({
    required String userId,
    required String goalId,
    String? authToken,
    StorageService? storageService,
  }) async {
    if (userId.isEmpty || goalId.isEmpty || userId == 'mock_user_1') return;

    final storage = storageService ?? await StorageService.init();
    var token = authToken ?? storage.getAuthToken();
    if (token == null || token.isEmpty) return;

    try {
      Future<http.Response> send(String bearer) => http.delete(
            Uri.parse('${AppConfig.apiBaseUrl}/goals/$goalId'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $bearer',
            },
          ).timeout(const Duration(seconds: 8));

      var response = await send(token);
      if (response.statusCode == 401) {
        final newToken = await AuthClientService.refreshSession(storage);
        if (newToken != null) {
          response = await send(newToken);
        }
      }

      if (kDebugMode && response.statusCode == 200) {
        debugPrint('✅ [GOAL DELETE] Objectif supprimé de PostgreSQL');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ [GOAL DELETE ERROR] $e');
    }
  }
}
