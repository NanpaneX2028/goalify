import 'package:flutter/foundation.dart';
import '../../features/dashboard/models/dashboard_models.dart';
import '../../features/new_goal/models/chat_message.dart';
import '../services/storage_service.dart';

class GoalProvider extends ChangeNotifier {
  final StorageService _storageService;

  UserProfile _user = MockData.user;
  MainGoal _mainGoal = MockData.mainGoal;
  List<MainGoal> _allGoals = [MockData.mainGoal];
  List<JourneyStep> _journeySteps = MockData.journeySteps;
  DailyChallenge _dailyChallenge = MockData.dailyChallenge;
  bool _isChallengeCompletedToday = false;

  GoalProvider(this._storageService) {
    _loadState();
  }

  // ── GETTERS ──────────────────────────────────────────
  UserProfile get user => _user;
  MainGoal get mainGoal => _mainGoal;
  List<MainGoal> get allGoals => _allGoals;
  List<JourneyStep> get journeySteps => _journeySteps;
  DailyChallenge get dailyChallenge => _dailyChallenge;
  bool get isChallengeCompletedToday => _isChallengeCompletedToday;

  void _loadState() {
    _user = _storageService.loadUserProfile();
    _mainGoal = _storageService.loadMainGoal();
    _allGoals = _storageService.loadAllGoals();
    _journeySteps = _storageService.loadJourneySteps();
    _dailyChallenge = _storageService.loadDailyChallenge();
    _isChallengeCompletedToday = _storageService.isChallengeCompletedToday();

    if (_allGoals.isEmpty) {
      _allGoals = [_mainGoal];
      _storageService.saveAllGoals(_allGoals);
    }

    _checkAndIncrementStreakOnLoad();
    notifyListeners();
  }

  void _checkAndIncrementStreakOnLoad() {
    final lastActiveStr = _storageService.getLastActiveDate();
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    if (lastActiveStr == null) {
      _storageService.updateLastActiveDate();
      return;
    }

    if (lastActiveStr != todayStr) {
      try {
        final lastActive = DateTime.parse(lastActiveStr);
        final differenceInDays = today.difference(lastActive).inDays;
        if (differenceInDays > 1) {
          _user = _user.copyWith(streakDays: 1);
          _storageService.saveUserProfile(_user);
        }
      } catch (e) {
        debugPrint('Error parsing last active date: $e');
      }
    }
  }

  // ── ADD XP & LEVEL LOGIC ─────────────────────────────
  Future<void> addXp(int amount) async {
    int newXp = _user.xpPoints + amount;
    int newLevel = _user.level;

    while (newXp >= newLevel * 100) {
      newLevel++;
    }

    _user = _user.copyWith(
      xpPoints: newXp,
      level: newLevel,
    );

    await _storageService.saveUserProfile(_user);
    notifyListeners();
  }

  // ── COMPLETE DAILY CHALLENGE (+50 XP) ────────────────
  Future<void> completeDailyChallenge() async {
    if (_isChallengeCompletedToday) return;

    _isChallengeCompletedToday = true;
    await _storageService.markChallengeCompletedToday();

    final lastActiveStr = _storageService.getLastActiveDate();
    final todayStr = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    if (lastActiveStr != todayStr) {
      int newStreak = _user.streakDays + 1;
      int newBest = newStreak > _user.bestStreakDays ? newStreak : _user.bestStreakDays;
      _user = _user.copyWith(streakDays: newStreak, bestStreakDays: newBest);
      await _storageService.updateLastActiveDate();
    }

    await addXp(_dailyChallenge.xpReward);
  }

  // ── SET GOAL FROM SMART RESULT (XP dynamique selon complexité) ──────
  Future<void> setGoalFromSmartResult(SmartGoalResult smartResult) async {
    final String goalId = 'goal_${DateTime.now().millisecondsSinceEpoch}';

    // Calcul dynamique de la valeur XP selon le nombre de jalons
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
    dynamicSteps.add(const JourneyStep(
      id: '1',
      title: 'Validation Objectif SMART',
      description: 'Objectif cadré et validé par l\'intelligence artificielle.',
      label: 'COMPLÉTÉ',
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

      String label = isCurrent ? 'ÉTAPE ACTUELLE' : (isLast ? 'OBJECTIF FINAL' : 'VERROUILLÉ');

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
    await _storageService.saveJourneySteps(_journeySteps);

    await addXp(20);
  }

  // ── DÉFINIR COMME OBJECTIF PRINCIPAL ─────────────────
  Future<void> setActiveGoal(MainGoal goal) async {
    _mainGoal = goal;
    await _storageService.saveMainGoal(_mainGoal);
    notifyListeners();
  }

  // ── BASCULER STATUT COMPLÉTÉ (XP Dynamique attribué) ─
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

    if (isNowComplete) {
      // Attribution dynamique des XP de cet objectif spécifique
      await addXp(goal.xpReward);
    } else {
      notifyListeners();
    }
  }

  // ── SUPPRIMER UN OBJECTIF ─────────────────────────────
  Future<void> deleteGoal(String goalId) async {
    final updatedList = _allGoals.where((g) => g.id != goalId).toList();
    _allGoals = updatedList;

    if (_mainGoal.id == goalId) {
      if (_allGoals.isNotEmpty) {
        _mainGoal = _allGoals.first;
      } else {
        _mainGoal = MockData.mainGoal;
        _allGoals = [_mainGoal];
      }
      await _storageService.saveMainGoal(_mainGoal);
    }

    await _storageService.saveAllGoals(_allGoals);
    notifyListeners();
  }

  // ── COMPLETE A JOURNEY STEP (+30 XP) ──────────────────
  Future<void> completeStep(String stepId) async {
    final index = _journeySteps.indexWhere((s) => s.id == stepId);
    if (index == -1) return;

    final currentStep = _journeySteps[index];

    if (currentStep.status == JourneyStepStatus.locked || currentStep.status == JourneyStepStatus.completed) {
      return;
    }

    final updatedSteps = List<JourneyStep>.from(_journeySteps);
    updatedSteps[index] = currentStep.copyWith(
      status: JourneyStepStatus.completed,
      label: 'COMPLÉTÉ',
    );

    if (index + 1 < updatedSteps.length) {
      final nextStep = updatedSteps[index + 1];
      if (nextStep.status == JourneyStepStatus.locked || nextStep.status == JourneyStepStatus.final_goal) {
        updatedSteps[index + 1] = nextStep.copyWith(
          status: JourneyStepStatus.current,
          label: 'ÉTAPE ACTUELLE',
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
    await _storageService.saveJourneySteps(_journeySteps);

    await addXp(30);
  }
}
