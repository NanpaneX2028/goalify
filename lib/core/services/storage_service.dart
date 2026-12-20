import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/dashboard/models/dashboard_models.dart';

class StorageService {
  static const String _userKey = 'user_profile';
  static const String _mainGoalKey = 'main_goal';
  static const String _allGoalsKey = 'all_goals_list';
  static const String _journeyStepsKey = 'journey_steps';
  static const String _lastActiveDateKey = 'last_active_date';
  static const String _activityHistoryKey = 'activity_history_map';
  static const String _authTokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _themeModeKey = 'theme_mode_setting';
  static const String _languageKey = 'language_code_setting';
  static const String _isFirstGoalCreationKey = 'is_first_goal_creation_flag';
  static const String _reminderHourKey = 'reminder_hour_setting';
  static const String _reminderMinuteKey = 'reminder_minute_setting';
  static const String _reminderFrequencyKey = 'reminder_frequency_setting';

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static StorageService? _instance;
  static String? _cachedAccessToken;
  static String? _cachedRefreshToken;

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    if (_instance != null) return _instance!;

    final prefs = await SharedPreferences.getInstance();

    try {
      _cachedAccessToken = await _secureStorage.read(key: _authTokenKey);
      _cachedRefreshToken = await _secureStorage.read(key: _refreshTokenKey);

      // Migration transparente depuis l'ancien stockage SharedPreferences non chiffré
      final legacyToken = prefs.getString(_authTokenKey);
      if (legacyToken != null && legacyToken.isNotEmpty) {
        if (_cachedAccessToken == null || _cachedAccessToken!.isEmpty) {
          _cachedAccessToken = legacyToken;
          await _secureStorage.write(key: _authTokenKey, value: legacyToken);
        }
        await prefs.remove(_authTokenKey);
      }
    } catch (e) {
      debugPrint('Secure storage init warning: $e');
    }

    _instance = StorageService(prefs);
    return _instance!;
  }

  // ── REMINDER PREFERENCES ──────────────────────────────
  int loadReminderHour() => _prefs.getInt(_reminderHourKey) ?? 20;
  int loadReminderMinute() => _prefs.getInt(_reminderMinuteKey) ?? 0;
  String loadReminderFrequency() => _prefs.getString(_reminderFrequencyKey) ?? 'daily';

  Future<void> saveReminderTime(int hour, int minute) async {
    await _prefs.setInt(_reminderHourKey, hour);
    await _prefs.setInt(_reminderMinuteKey, minute);
  }

  Future<void> saveReminderFrequency(String frequency) async {
    await _prefs.setString(_reminderFrequencyKey, frequency);
  }

  // ── LANGUAGE CODE ────────────────────────────────────
  String loadLanguageCode() => _prefs.getString(_languageKey) ?? 'system';

  bool get isEnPreferred {
    final code = loadLanguageCode();
    if (code == 'en') return true;
    if (code == 'fr') return false;
    final systemLang = WidgetsBinding.instance.platformDispatcher.locale.languageCode.toLowerCase();
    return !systemLang.startsWith('fr');
  }

  Future<void> saveLanguageCode(String code) async {
    await _prefs.setString(_languageKey, code);
  }

  // ── FIRST GOAL CREATION FLAG ─────────────────────────
  bool isFirstGoalCreation() => _prefs.getBool(_isFirstGoalCreationKey) ?? false;

  Future<void> setFirstGoalCreationFlag(bool flag) async {
    await _prefs.setBool(_isFirstGoalCreationKey, flag);
  }

  // ── THEME MODE ───────────────────────────────────────
  ThemeMode loadThemeMode() {
    final str = _prefs.getString(_themeModeKey);
    if (str == 'light') return ThemeMode.light;
    if (str == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final str = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark  => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_themeModeKey, str);
  }

  // ── AUTH TOKENS (STOCKAGE CHIFFRÉ) ───────────────────
  String? getAuthToken() => _cachedAccessToken;
  String? getRefreshToken() => _cachedRefreshToken;
  bool get hasAuthToken => _cachedAccessToken != null && _cachedAccessToken!.isNotEmpty;

  Future<void> saveAuthTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _cachedAccessToken = accessToken;
    await _secureStorage.write(key: _authTokenKey, value: accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      _cachedRefreshToken = refreshToken;
      await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    }
    if (_prefs.containsKey(_authTokenKey)) {
      await _prefs.remove(_authTokenKey);
    }
  }

  Future<void> saveAuthToken(String token) async {
    await saveAuthTokens(accessToken: token);
  }

  Future<void> clearAuthToken() async {
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    try {
      await _secureStorage.delete(key: _authTokenKey);
      await _secureStorage.delete(key: _refreshTokenKey);
    } catch (e) {
      debugPrint('Secure storage clear warning: $e');
    }
    await _prefs.remove(_authTokenKey);
  }

  Future<void> clearUserSession() async {
    await _prefs.remove(_userKey);
    await _prefs.remove(_mainGoalKey);
    await _prefs.remove(_allGoalsKey);
    await _prefs.remove(_journeyStepsKey);
    await _prefs.remove(_lastActiveDateKey);
    await _prefs.remove(_activityHistoryKey);
    await _prefs.remove(_isFirstGoalCreationKey);
    await clearAuthToken();
  }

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
    return MockData.userFor(isEnPreferred);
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
    return MockData.mainGoalFor(isEnPreferred);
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
    return [MockData.mainGoalFor(isEnPreferred)];
  }

  Future<void> saveAllGoals(List<MainGoal> goals) async {
    final jsonList = goals.map((g) => g.toJson()).toList();
    await _prefs.setString(_allGoalsKey, jsonEncode(jsonList));
  }

  // ── JOURNEY STEPS PAR OBJECTIF ────────────────────────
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
    return MockData.journeyStepsFor(isEnPreferred);
  }

  List<JourneyStep> loadJourneyStepsForGoal(String goalId) {
    final raw = _prefs.getString('${_journeyStepsKey}_$goalId');
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list.map((item) => JourneyStep.fromJson(item as Map<String, dynamic>)).toList();
      } catch (e) {
        debugPrint('Error loading journey steps for goal $goalId: $e');
      }
    }
    return loadJourneySteps();
  }

  Future<void> saveJourneySteps(List<JourneyStep> steps) async {
    final jsonList = steps.map((step) => step.toJson()).toList();
    await _prefs.setString(_journeyStepsKey, jsonEncode(jsonList));
  }

  Future<void> saveJourneyStepsForGoal(String goalId, List<JourneyStep> steps) async {
    final jsonList = steps.map((step) => step.toJson()).toList();
    await _prefs.setString('${_journeyStepsKey}_$goalId', jsonEncode(jsonList));
    await saveJourneySteps(steps);
  }

  // ── STREAK & ACTIVITY HISTORY (GITHUB-STYLE) ──────────
  String? getLastActiveDate() => _prefs.getString(_lastActiveDateKey);

  Future<void> updateLastActiveDate() async {
    await _prefs.setString(_lastActiveDateKey, _formatDate(DateTime.now()));
  }

  Map<String, int> loadActivityHistory() {
    final raw = _prefs.getString(_activityHistoryKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return map.map((k, v) => MapEntry(k, v as int));
      } catch (e) {
        debugPrint('Error loading activity history: $e');
      }
    }
    return {};
  }

  Future<void> recordTodayActivity() async {
    final history = loadActivityHistory();
    final todayStr = _formatDate(DateTime.now());
    history[todayStr] = (history[todayStr] ?? 0) + 1;
    await _prefs.setString(_activityHistoryKey, jsonEncode(history));
  }

  String _formatDate(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
