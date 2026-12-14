import 'package:flutter/foundation.dart';
import '../../features/dashboard/models/dashboard_models.dart';
import '../../features/new_goal/models/chat_message.dart';
import '../services/auth_client_service.dart';
import '../services/goal_client_service.dart';
import '../services/notification_service.dart';
import '../services/revenue_cat_service.dart';
import '../services/storage_service.dart';
import '../services/user_client_service.dart';

class GoalProvider extends ChangeNotifier {
  final StorageService _storageService;

  UserProfile _user = MockData.user;
  MainGoal _mainGoal = MockData.mainGoal;
  List<MainGoal> _allGoals = [MockData.mainGoal];
  List<JourneyStep> _journeySteps = MockData.journeySteps;
  bool _isEn = false;

  GoalProvider(this._storageService) {
    _loadState();
  }

  void updateLanguage(bool isEn) {
    if (_isEn != isEn) {
      _isEn = isEn;
      if (_user.id.isEmpty || _user.id == 'mock_user_1') {
        _user = MockData.userFor(_isEn);
        _mainGoal = MockData.mainGoalFor(_isEn);
        _allGoals = [MockData.mainGoalFor(_isEn)];
        _journeySteps = MockData.journeyStepsFor(_isEn);
        notifyListeners();
      }
    }
  }

  // ── GETTERS ──────────────────────────────────────────
  UserProfile get user => _user;
  bool get isPremium => _user.isPremium;
  MainGoal get mainGoal => _mainGoal;
  List<MainGoal> get allGoals => _allGoals;
  List<JourneyStep> get journeySteps => _journeySteps;
  Map<String, int> get activityHistory => _storageService.loadActivityHistory();
  bool get isFirstGoalCreation => _storageService.isFirstGoalCreation();

  Future<void> setPremiumStatus(bool isPremium) async {
    _user = _user.copyWith(isPremium: isPremium);
    await _saveUserProfileAndSync();
    notifyListeners();
  }

  Future<void> syncPremiumWithRevenueCat() async {
    if (RevenueCatService.isConfigured) {
      try {
        await RevenueCatService.init(_user.id);
        final isActive = await RevenueCatService.checkActiveSubscription();
        if (_user.isPremium != isActive) {
          _user = _user.copyWith(isPremium: isActive);
          await _saveUserProfileAndSync();
          notifyListeners();
        }
      } catch (e) {
        debugPrint('⚠️ [REVENUECAT SYNC FAIL] $e');
      }
    }
  }

  Future<void> markFirstGoalCreated() async {
    await _storageService.setFirstGoalCreationFlag(false);
  }

  void _loadState() {
    _user = _storageService.loadUserProfile();
    _mainGoal = _storageService.loadMainGoal();
    _allGoals = _storageService.loadAllGoals();
    _journeySteps = _storageService.loadJourneyStepsForGoal(_mainGoal.id);

    if (_allGoals.isEmpty) {
      _allGoals = [_mainGoal];
      _storageService.saveAllGoals(_allGoals);
    }

    notifyListeners();

    fetchAndSyncUserGoalsFromServer();
  }

  Future<void> fetchAndSyncUserGoalsFromServer() async {
    if (_user.id.isEmpty || _user.id == 'mock_user_1') return;

    final token = _storageService.getAuthToken();
    final remoteGoals = await GoalClientService.fetchUserGoalsFromServer(
      userId: _user.id,
      authToken: token,
      storageService: _storageService,
    );

    if (remoteGoals != null && remoteGoals.isNotEmpty) {
      _allGoals = remoteGoals;
      _mainGoal = _allGoals.firstWhere(
        (g) => g.status == 'en_cours',
        orElse: () => _allGoals.first,
      );
      _journeySteps = _storageService.loadJourneyStepsForGoal(_mainGoal.id);

      await _storageService.saveMainGoal(_mainGoal);
      await _storageService.saveAllGoals(_allGoals);
      notifyListeners();
    }
  }

  Future<void> onUserAuthenticated(UserProfile authenticatedUser, {bool isNewUser = false}) async {
    if (isNewUser) {
      await _storageService.setFirstGoalCreationFlag(true);
      _user = authenticatedUser.copyWith(streakDays: 0, bestStreakDays: 0);
      _allGoals = [];
      _mainGoal = MainGoal(
        id: 'initial_goal',
        title: _isEn ? 'Create Your 1st Goal' : 'Créez votre 1er Objectif',
        subtitle: _isEn ? 'Tap + to start with your AI mentor' : 'Appuyez sur + pour démarrer avec votre mentor IA',
        status: 'en_cours',
        progress: 0.0,
        stepsCompleted: 0,
        stepsTotal: 1,
        xpReward: 150,
      );
      _journeySteps = [
        JourneyStep(
          id: '1',
          title: _isEn ? 'Sanctuary Initialization' : 'Initialisation du Sanctuaire',
          description: _isEn ? 'Chat with your AI mentor to define your ambition.' : 'Discitez avec votre mentor IA pour définir votre première ambition.',
          label: _isEn ? 'TO DO' : 'À FAIRE',
          status: JourneyStepStatus.current,
        ),
      ];
    } else {
      _user = authenticatedUser;
      _allGoals = _storageService.loadAllGoals();
      _mainGoal = _storageService.loadMainGoal();
      _journeySteps = _storageService.loadJourneyStepsForGoal(_mainGoal.id);
    }

    await _saveUserProfileAndSync();
    await _storageService.saveMainGoal(_mainGoal);
    await _storageService.saveAllGoals(_allGoals);
    await _storageService.saveJourneyStepsForGoal(_mainGoal.id, _journeySteps);

    notifyListeners();

    await fetchAndSyncUserGoalsFromServer();
  }

  Future<void> logout() async {
    await AuthClientService.logout(_storageService);
    await _storageService.clearUserSession();
    _user = MockData.userFor(_isEn);
    _mainGoal = MockData.mainGoalFor(_isEn);
    _allGoals = [MockData.mainGoalFor(_isEn)];
    _journeySteps = MockData.journeyStepsFor(_isEn);
    notifyListeners();
  }

  Future<void> _saveUserProfileAndSync() async {
    await _storageService.saveUserProfile(_user);
    final token = _storageService.getAuthToken();
    UserClientService.syncUserProfile(
      _user,
      token,
      storageService: _storageService,
    );
  }

  Future<void> _syncGoalToServer(MainGoal goal, [List<JourneyStep>? steps]) async {
    final token = _storageService.getAuthToken();
    GoalClientService.syncGoalToServer(
      userId: _user.id,
      goal: goal,
      steps: steps,
      authToken: token,
      storageService: _storageService,
    );
  }

  Future<void> _deleteGoalFromServer(String goalId) async {
    final token = _storageService.getAuthToken();
    GoalClientService.deleteGoalFromServer(
      userId: _user.id,
      goalId: goalId,
      authToken: token,
      storageService: _storageService,
    );
  }

  // ── ADD XP & LEVEL LOGIC (avec Célébration par Notification) ─────────
  Future<void> addXp(int amount) async {
    int oldLevel = _user.level;
    int newXp = _user.xpPoints + amount;
    int newLevel = _user.level;

    while (newXp >= newLevel * 100) {
      newLevel++;
    }

    _user = _user.copyWith(
      xpPoints: newXp,
      level: newLevel,
    );

    await _saveUserProfileAndSync();

    // 🏆 Célébration par notification si l'élève monte en niveau !
    if (newLevel > oldLevel) {
      NotificationService.showLevelUpNotification(newLevel: newLevel);
    }

    notifyListeners();
  }

  // ── SET GOAL FROM SMART RESULT ───────────────────────
  Future<void> setGoalFromSmartResult(SmartGoalResult smartResult) async {
    final String goalId = 'goal_${DateTime.now().millisecondsSinceEpoch}';
    final int dynamicXpReward = 100 + (smartResult.milestones.length * 40);

    final newGoal = MainGoal(
      id: goalId,
      title: smartResult.reformulated,
      subtitle: 'S: ${smartResult.specific} | T: ${smartResult.timeBound}',
      status: 'en_cours',
      progress: 0.20,
      stepsCompleted: 1,
      stepsTotal: smartResult.milestones.length + 1,
      xpReward: dynamicXpReward,
    );

    _mainGoal = newGoal;

    final updatedList = List<MainGoal>.from(_allGoals)..insert(0, newGoal);
    _allGoals = updatedList;

    List<JourneyStep> dynamicSteps = [];
    dynamicSteps.add(JourneyStep(
      id: '1',
      title: _isEn ? 'SMART Goal Validation' : 'Validation Objectif SMART',
      description: _isEn ? 'Goal framed and validated by AI.' : 'Objectif cadré et validé par l\'intelligence artificielle.',
      label: _isEn ? 'COMPLETED' : 'COMPLÉTÉ',
      status: JourneyStepStatus.completed,
      isLeft: false,
    ));

    for (int i = 0; i < smartResult.milestones.length; i++) {
      final stepId = '${i + 2}';
      final milestone = smartResult.milestones[i];
      final isCurrent = i == 0;
      final isLast = i == smartResult.milestones.length - 1;

      JourneyStepStatus status = isCurrent
          ? JourneyStepStatus.current
          : JourneyStepStatus.locked;

      if (isLast) {
        status = JourneyStepStatus.final_goal;
        if (isCurrent) {
          status = JourneyStepStatus.current;
        }
      }

      String label = isCurrent
          ? (_isEn ? 'CURRENT STEP' : 'ÉTAPE ACTUELLE')
          : (isLast ? (_isEn ? 'FINAL GOAL' : 'OBJECTIF FINAL') : (_isEn ? 'LOCKED' : 'VERROUILLÉ'));

      dynamicSteps.add(JourneyStep(
        id: stepId,
        title: milestone.title,
        description: milestone.description,
        label: label,
        status: status,
        isLeft: i % 2 == 1,
      ));
    }

    _journeySteps = dynamicSteps;

    _mainGoal = newGoal.copyWith(stepsTotal: _journeySteps.length);

    await _storageService.saveMainGoal(_mainGoal);
    await _storageService.saveAllGoals(_allGoals);
    await _storageService.saveJourneyStepsForGoal(_mainGoal.id, _journeySteps);

    await _syncGoalToServer(_mainGoal, _journeySteps);

    await addXp(20);
  }

  Future<void> setActiveGoal(MainGoal goal) async {
    _mainGoal = goal;
    _journeySteps = _storageService.loadJourneyStepsForGoal(goal.id);

    await _storageService.saveMainGoal(_mainGoal);
    await _storageService.saveJourneyStepsForGoal(_mainGoal.id, _journeySteps);

    await _syncGoalToServer(_mainGoal, _journeySteps);
    notifyListeners();
  }

  Future<void> toggleGoalCompletion(String goalId) async {
    final index = _allGoals.indexWhere((g) => g.id == goalId);
    if (index == -1) return;

    final goal = _allGoals[index];
    final isNowComplete = goal.status != 'complete';
    final newStatus = isNowComplete ? 'complete' : 'en_cours';
    final newProgress = isNowComplete ? 1.0 : 0.40;

    final updatedGoal = goal.copyWith(
      status: newStatus,
      progress: newProgress,
      stepsCompleted: isNowComplete ? goal.stepsTotal : (goal.stepsTotal * 0.4).round(),
    );

    final updatedList = List<MainGoal>.from(_allGoals);
    updatedList[index] = updatedGoal;
    _allGoals = updatedList;

    if (_mainGoal.id == goalId) {
      _mainGoal = updatedGoal;
      await _storageService.saveMainGoal(_mainGoal);
    }

    await _storageService.saveAllGoals(_allGoals);

    await _syncGoalToServer(updatedGoal, _journeySteps);

    if (isNowComplete) {
      await addXp(goal.xpReward);
    } else {
      notifyListeners();
    }
  }

  Future<void> deleteGoal(String goalId) async {
    final updatedList = _allGoals.where((g) => g.id != goalId).toList();
    _allGoals = updatedList;

    if (_mainGoal.id == goalId) {
      if (_allGoals.isNotEmpty) {
        _mainGoal = _allGoals.first;
        _journeySteps = _storageService.loadJourneyStepsForGoal(_mainGoal.id);
      } else {
        _mainGoal = MainGoal(
          id: 'initial_goal',
          title: _isEn ? 'Create Your 1st Goal' : 'Créez votre 1er Objectif',
          subtitle: _isEn ? 'Tap + to start with your AI mentor' : 'Appuyez sur + pour démarrer avec votre mentor IA',
          status: 'en_cours',
          progress: 0.0,
          stepsCompleted: 0,
          stepsTotal: 1,
          xpReward: 150,
        );
        _allGoals = [];
        _journeySteps = [];
      }
      await _storageService.saveMainGoal(_mainGoal);
      await _storageService.saveJourneyStepsForGoal(_mainGoal.id, _journeySteps);
    }

    await _storageService.saveAllGoals(_allGoals);

    await _deleteGoalFromServer(goalId);

    notifyListeners();
  }

  Future<void> completeStep(String stepId) async {
    final index = _journeySteps.indexWhere((s) => s.id == stepId);
    if (index == -1) return;

    final currentStep = _journeySteps[index];

    if (currentStep.status == JourneyStepStatus.locked || currentStep.status == JourneyStepStatus.completed) {
      return;
    }

    await _storageService.recordTodayActivity();

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final lastActiveStr = _storageService.getLastActiveDate();

    if (lastActiveStr != todayStr) {
      int newStreak = _user.streakDays + 1;
      int newBest = newStreak > _user.bestStreakDays ? newStreak : _user.bestStreakDays;
      _user = _user.copyWith(streakDays: newStreak, bestStreakDays: newBest);
      await _storageService.updateLastActiveDate();
    }

    final updatedSteps = List<JourneyStep>.from(_journeySteps);
    updatedSteps[index] = currentStep.copyWith(
      status: JourneyStepStatus.completed,
      label: _isEn ? 'COMPLETED' : 'COMPLÉTÉ',
    );

    if (index + 1 < updatedSteps.length) {
      final nextStep = updatedSteps[index + 1];
      if (nextStep.status == JourneyStepStatus.locked || nextStep.status == JourneyStepStatus.final_goal) {
        updatedSteps[index + 1] = nextStep.copyWith(
          status: JourneyStepStatus.current,
          label: _isEn ? 'CURRENT STEP' : 'ÉTAPE ACTUELLE',
        );
      }
    }

    int completedCount = updatedSteps.where((s) => s.status == JourneyStepStatus.completed).length;
    double newProgress = completedCount / updatedSteps.length;

    _mainGoal = _mainGoal.copyWith(
      stepsCompleted: completedCount,
      progress: newProgress,
      status: completedCount == updatedSteps.length ? 'complete' : 'en_cours',
    );

    _journeySteps = updatedSteps;

    final goalIndex = _allGoals.indexWhere((g) => g.id == _mainGoal.id);
    if (goalIndex != -1) {
      final updatedList = List<MainGoal>.from(_allGoals);
      updatedList[goalIndex] = _mainGoal;
      _allGoals = updatedList;
      await _storageService.saveAllGoals(_allGoals);
    }

    await _storageService.saveMainGoal(_mainGoal);
    await _storageService.saveJourneyStepsForGoal(_mainGoal.id, _journeySteps);

    await _syncGoalToServer(_mainGoal, _journeySteps);

    await addXp(30);
  }
}
