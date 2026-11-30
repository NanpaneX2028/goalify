import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/dashboard/models/dashboard_models.dart';

class StorageService {
  static const String _userKey = 'user_profile';
  static const String _mainGoalKey = 'main_goal';
  static const String _allGoalsKey = 'all_goals_list';
  static const String _journeyStepsKey = 'journey_steps';
  static const String _dailyChallengeKey = 'daily_challenge';
  static const String _lastActiveDateKey = 'last_active_date';
  static const String _challengeCompletedKey = 'challenge_completed_date';
  static const String _authTokenKey = 'auth_token';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // ── AUTH TOKEN ───────────────────────────────────────
  String? getAuthToken() => _prefs.getString(_authTokenKey);
  Future<void> saveAuthToken(String token) async => await _prefs.setString(_authTokenKey, token);
  Future<void> clearAuthToken() async => await _prefs.remove(_authTokenKey);
  bool get hasAuthToken => _prefs.getString(_authTokenKey) != null;

  // ── USER PROFILE ─────────────────────────────────────
  UserProfile loadUserProfile() {
    final raw = _prefs.getString(_userKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return UserProfile.fromJson(map);
      } catch (e) {
        debugPrint('Error loading user profile: $e');
      }
    }
    return MockData.user;
  }

  Future<void> saveUserProfile(UserProfile user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  // ── MAIN GOAL ────────────────────────────────────────
  MainGoal loadMainGoal() {
    final raw = _prefs.getString(_mainGoalKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return MainGoal.fromJson(map);
      } catch (e) {
        debugPrint('Error loading main goal: $e');
      }
    }
    return MockData.mainGoal;
  }

  Future<void> saveMainGoal(MainGoal mainGoal) async {
    await _prefs.setString(_mainGoalKey, jsonEncode(mainGoal.toJson()));
  }

  // ── ALL GOALS LIST ───────────────────────────────────
  List<MainGoal> loadAllGoals() {
    final raw = _prefs.getString(_allGoalsKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list.map((item) => MainGoal.fromJson(item as Map<String, dynamic>)).toList();
      } catch (e) {
        debugPrint('Error loading all goals: $e');
      }
    }
    return [MockData.mainGoal];
  }

  Future<void> saveAllGoals(List<MainGoal> goals) async {
    final jsonList = goals.map((g) => g.toJson()).toList();
    await _prefs.setString(_allGoalsKey, jsonEncode(jsonList));
  }

  // ── JOURNEY STEPS ────────────────────────────────────
  List<JourneyStep> loadJourneySteps() {
    final raw = _prefs.getString(_journeyStepsKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list.map((item) => JourneyStep.fromJson(item as Map<String, dynamic>)).toList();
      } catch (e) {
        debugPrint('Error loading journey steps: $e');
      }
    }
    return MockData.journeySteps;
  }

  Future<void> saveJourneySteps(List<JourneyStep> steps) async {
    final jsonList = steps.map((step) => step.toJson()).toList();
    await _prefs.setString(_journeyStepsKey, jsonEncode(jsonList));
  }

  // ── DAILY CHALLENGE ──────────────────────────────────
  DailyChallenge loadDailyChallenge() {
    final raw = _prefs.getString(_dailyChallengeKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return DailyChallenge.fromJson(map);
      } catch (e) {
        debugPrint('Error loading daily challenge: $e');
      }
    }
    return MockData.dailyChallenge;
  }

  Future<void> saveDailyChallenge(DailyChallenge challenge) async {
    await _prefs.setString(_dailyChallengeKey, jsonEncode(challenge.toJson()));
  }

  // ── CHALLENGE COMPLETION STATUS ──────────────────────
  bool isChallengeCompletedToday() {
    final lastDateStr = _prefs.getString(_challengeCompletedKey);
    if (lastDateStr == null) return false;
    final todayStr = _formatDate(DateTime.now());
    return lastDateStr == todayStr;
  }

  Future<void> markChallengeCompletedToday() async {
    final todayStr = _formatDate(DateTime.now());
    await _prefs.setString(_challengeCompletedKey, todayStr);
  }

  // ── STREAK TRACKING ──────────────────────────────────
  String? getLastActiveDate() => _prefs.getString(_lastActiveDateKey);

  Future<void> updateLastActiveDate() async {
    await _prefs.setString(_lastActiveDateKey, _formatDate(DateTime.now()));
  }

  String _formatDate(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
