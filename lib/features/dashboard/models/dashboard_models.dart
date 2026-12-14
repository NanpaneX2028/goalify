// dashboard_models.dart : les modèles de données du Dashboard

// Modèle Utilisateur
class UserProfile {
  final String id;
  final String name;
  final int level;
  final int streakDays;     // 🔥 nombre de jours consécutifs
  final int bestStreakDays; // 🏆 meilleur record de streak
  final int xpPoints;       // ⭐ points d'expérience
  final String adnProfileTitle;
  final String adnProfileDescription;
  final bool isPremium;     // 💎 Statut d'abonnement Hard Paywall

  const UserProfile({
    this.id = '',
    required this.name,
    required this.level,
    required this.streakDays,
    this.bestStreakDays = 1,
    required this.xpPoints,
    this.adnProfileTitle = 'Le Sprinter Ambitieux',
    this.adnProfileDescription = 'Tu excelles sur les défis courts et intenses. Ton pic d\'efficacité est atteint le matin.',
    this.isPremium = false,
  });

  int get xpInCurrentLevel => xpPoints % 100;
  int get xpForNextLevel => 100;
  double get levelProgress => (xpPoints % 100) / 100.0;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Utilisateur',
      level: json['level'] as int? ?? 1,
      streakDays: json['streakDays'] as int? ?? json['streak_days'] as int? ?? 0,
      bestStreakDays: json['bestStreakDays'] as int? ?? json['best_streak_days'] as int? ?? 0,
      xpPoints: json['xpPoints'] as int? ?? json['xp_points'] as int? ?? 50,
      adnProfileTitle: json['adnProfileTitle'] as String? ?? 'Élève Goalify',
      adnProfileDescription: json['adnProfileDescription'] as String? ?? '',
      isPremium: json['isPremium'] as bool? ?? json['is_premium'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'level': level,
        'streakDays': streakDays,
        'bestStreakDays': bestStreakDays,
        'xpPoints': xpPoints,
        'adnProfileTitle': adnProfileTitle,
        'adnProfileDescription': adnProfileDescription,
        'isPremium': isPremium,
      };

  UserProfile copyWith({
    String? id,
    String? name,
    int? level,
    int? streakDays,
    int? bestStreakDays,
    int? xpPoints,
    String? adnProfileTitle,
    String? adnProfileDescription,
    bool? isPremium,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      bestStreakDays: bestStreakDays ?? this.bestStreakDays,
      xpPoints: xpPoints ?? this.xpPoints,
      adnProfileTitle: adnProfileTitle ?? this.adnProfileTitle,
      adnProfileDescription: adnProfileDescription ?? this.adnProfileDescription,
      isPremium: isPremium ?? this.isPremium,
    );
  }
}

// Modèle Objectif Principal
class MainGoal {
  final String id;
  final String title;
  final String subtitle;
  final String status; // 'en_cours', 'complete', 'pause'
  final double progress; // 0.0 à 1.0
  final int stepsCompleted;
  final int stepsTotal;
  final int xpReward;

  const MainGoal({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.progress,
    required this.stepsCompleted,
    required this.stepsTotal,
    this.xpReward = 150,
  });

  factory MainGoal.fromJson(Map<String, dynamic> json) {
    return MainGoal(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Objectif',
      subtitle: json['subtitle'] as String? ?? '',
      status: json['status'] as String? ?? 'en_cours',
      progress: (json['progress'] as num? ?? 0.0).toDouble(),
      stepsCompleted: json['stepsCompleted'] as int? ?? json['steps_completed'] as int? ?? 0,
      stepsTotal: json['stepsTotal'] as int? ?? json['steps_total'] as int? ?? 1,
      xpReward: json['xpReward'] as int? ?? json['xp_reward'] as int? ?? 150,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'status': status,
        'progress': progress,
        'stepsCompleted': stepsCompleted,
        'stepsTotal': stepsTotal,
        'xpReward': xpReward,
      };

  MainGoal copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? status,
    double? progress,
    int? stepsCompleted,
    int? stepsTotal,
    int? xpReward,
  }) {
    return MainGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      stepsCompleted: stepsCompleted ?? this.stepsCompleted,
      stepsTotal: stepsTotal ?? this.stepsTotal,
      xpReward: xpReward ?? this.xpReward,
    );
  }
}

// Statut d'une étape
enum JourneyStepStatus { completed, current, locked, reward, final_goal }

// Modèle d'une Étape du Parcours (Journey Step)
class JourneyStep {
  final String id;
  final String title;
  final String description;
  final String? label;
  final JourneyStepStatus status;
  final bool isLeft; // alignement alterné sur le chemin

  const JourneyStep({
    required this.id,
    required this.title,
    this.description = '',
    this.label,
    required this.status,
    this.isLeft = false,
  });

  factory JourneyStep.fromJson(Map<String, dynamic> json) {
    return JourneyStep(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      label: json['label'] as String?,
      status: JourneyStepStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => JourneyStepStatus.locked,
      ),
      isLeft: json['isLeft'] as bool? ?? json['is_left'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'label': label,
        'status': status.name,
        'isLeft': isLeft,
      };

  JourneyStep copyWith({
    String? id,
    String? title,
    String? description,
    String? label,
    JourneyStepStatus? status,
    bool? isLeft,
  }) {
    return JourneyStep(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      label: label ?? this.label,
      status: status ?? this.status,
      isLeft: isLeft ?? this.isLeft,
    );
  }
}

// Modèle du Défi Quotidien
class DailyChallenge {
  final String id;
  final String title;
  final String timeRemaining;
  final int xpReward;
  final bool hasStreakProtection;

  const DailyChallenge({
    required this.id,
    required this.title,
    required this.timeRemaining,
    required this.xpReward,
    this.hasStreakProtection = true,
  });

  factory DailyChallenge.fromJson(Map<String, dynamic> json) {
    return DailyChallenge(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      timeRemaining: json['timeRemaining'] as String? ?? json['time_remaining'] as String? ?? '4h',
      xpReward: json['xpReward'] as int? ?? json['xp_reward'] as int? ?? 50,
      hasStreakProtection: json['hasStreakProtection'] as bool? ?? json['has_streak_protection'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'timeRemaining': timeRemaining,
        'xpReward': xpReward,
        'hasStreakProtection': hasStreakProtection,
      };
}

// Données fictives de démarrage (Mock Data)
class MockData {
  static const UserProfile user = UserProfile(
    id: 'mock_user_1',
    name: 'Alex Rivers',
    level: 12,
    streakDays: 7,
    bestStreakDays: 14,
    xpPoints: 450,
    adnProfileTitle: 'Le Sprinter Ambitieux',
    adnProfileDescription: 'Tu excelles sur les défis courts et intenses. Ton pic d\'efficacité est atteint le matin.',
  );

  static const UserProfile userEn = UserProfile(
    id: 'mock_user_1',
    name: 'Alex Rivers',
    level: 12,
    streakDays: 7,
    bestStreakDays: 14,
    xpPoints: 450,
    adnProfileTitle: 'The Ambitious Sprinter',
    adnProfileDescription: 'You excel at short, intense challenges. Your peak efficiency is reached in the morning.',
  );

  static UserProfile userFor(bool isEn) => isEn ? userEn : user;

  static const MainGoal mainGoal = MainGoal(
    id: '1',
    title: 'Développer une Application Flutter & Node.js',
    subtitle: 'Niveau 3 - 5 étapes restantes',
    status: 'en_cours',
    progress: 0.40,
    stepsCompleted: 2,
    stepsTotal: 5,
    xpReward: 260,
  );

  static const MainGoal mainGoalEn = MainGoal(
    id: '1',
    title: 'Build a Flutter & Node.js App',
    subtitle: 'Level 3 - 5 steps remaining',
    status: 'en_cours',
    progress: 0.40,
    stepsCompleted: 2,
    stepsTotal: 5,
    xpReward: 260,
  );

  static MainGoal mainGoalFor(bool isEn) => isEn ? mainGoalEn : mainGoal;

  static const List<JourneyStep> journeySteps = [
    JourneyStep(
      id: '1',
      title: 'Maquetter l\'Interface Mobile',
      description: 'Concevez l\'UI du Dashboard avec Material 3.',
      label: 'COMPLÉTÉ',
      status: JourneyStepStatus.completed,
      isLeft: false,
    ),
    JourneyStep(
      id: '2',
      title: 'Configurer Ollama & Backend Express',
      description: 'Liez le serveur Node.js à Ollama pour la reformulation SMART.',
      label: 'ÉTAPE ACTUELLE',
      status: JourneyStepStatus.current,
      isLeft: true,
    ),
    JourneyStep(
      id: '3',
      title: 'Implémenter le Mode Sombre & In-App Purchases',
      description: 'Intégrez RevenueCat pour la gestion des abonnements.',
      label: 'À VENIR',
      status: JourneyStepStatus.locked,
      isLeft: false,
    ),
    JourneyStep(
      id: '4',
      title: 'Récompense de Milieu de Parcours',
      description: 'Débloquez un badge de Maître Stratège.',
      label: 'RÉCOMPENSE',
      status: JourneyStepStatus.reward,
      isLeft: true,
    ),
    JourneyStep(
      id: '5',
      title: 'Lancement sur le Cloud & Stores',
      description: 'Déployez le backend sur Railway et l\'APK sur Google Play.',
      label: 'OBJECTIF FINAL',
      status: JourneyStepStatus.final_goal,
      isLeft: false,
    ),
  ];

  static const List<JourneyStep> journeyStepsEn = [
    JourneyStep(
      id: '1',
      title: 'Design the Mobile UI',
      description: 'Design the Dashboard UI using Material 3.',
      label: 'COMPLETED',
      status: JourneyStepStatus.completed,
      isLeft: false,
    ),
    JourneyStep(
      id: '2',
      title: 'Configure Ollama & Express Backend',
      description: 'Connect the Node.js server to Ollama for SMART goal crafting.',
      label: 'CURRENT STEP',
      status: JourneyStepStatus.current,
      isLeft: true,
    ),
    JourneyStep(
      id: '3',
      title: 'Implement Dark Mode & In-App Purchases',
      description: 'Integrate RevenueCat for subscription management.',
      label: 'UPCOMING',
      status: JourneyStepStatus.locked,
      isLeft: false,
    ),
    JourneyStep(
      id: '4',
      title: 'Mid-Journey Reward',
      description: 'Unlock a Master Strategist badge.',
      label: 'REWARD',
      status: JourneyStepStatus.reward,
      isLeft: true,
    ),
    JourneyStep(
      id: '5',
      title: 'Cloud & Store Launch',
      description: 'Deploy the backend to Railway and publish the APK on Google Play.',
      label: 'FINAL GOAL',
      status: JourneyStepStatus.final_goal,
      isLeft: false,
    ),
  ];

  static List<JourneyStep> journeyStepsFor(bool isEn) =>
      isEn ? journeyStepsEn : journeySteps;

  static const DailyChallenge dailyChallenge = DailyChallenge(
    id: 'dc1',
    title: 'Valider 1 jalon de votre feuille de route',
    timeRemaining: '4h 12m',
    xpReward: 50,
    hasStreakProtection: true,
  );

  static const DailyChallenge dailyChallengeEn = DailyChallenge(
    id: 'dc1',
    title: 'Complete 1 milestone on your roadmap',
    timeRemaining: '4h 12m',
    xpReward: 50,
    hasStreakProtection: true,
  );
}
