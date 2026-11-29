// dashboard_models.dart : les modèles de données du Dashboard

// Modèle Utilisateur
class UserProfile {
  final String name;
  final int level;
  final int streakDays;     // 🔥 nombre de jours consécutifs
  final int bestStreakDays; // 🏆 meilleur record de streak
  final int xpPoints;       // ⭐ points d'expérience
  final String adnProfileTitle;
  final String adnProfileDescription;

  const UserProfile({
    required this.name,
    required this.level,
    required this.streakDays,
    this.bestStreakDays = 1,
    required this.xpPoints,
    this.adnProfileTitle = 'Le Sprinter Ambitieux',
    this.adnProfileDescription = 'Tu excelles sur les défis courts et intenses. Ton pic d\'efficacité est atteint le matin.',
  });

  int get xpInCurrentLevel => xpPoints % 100;
  int get xpForNextLevel => 100;
  double get levelProgress => (xpPoints % 100) / 100.0;

  UserProfile copyWith({
    String? name,
    int? level,
    int? streakDays,
    int? bestStreakDays,
    int? xpPoints,
    String? adnProfileTitle,
    String? adnProfileDescription,
  }) {
    return UserProfile(
      name: name ?? this.name,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      bestStreakDays: bestStreakDays ?? this.bestStreakDays,
      xpPoints: xpPoints ?? this.xpPoints,
      adnProfileTitle: adnProfileTitle ?? this.adnProfileTitle,
      adnProfileDescription: adnProfileDescription ?? this.adnProfileDescription,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'level': level,
        'streakDays': streakDays,
        'bestStreakDays': bestStreakDays,
        'xpPoints': xpPoints,
        'adnProfileTitle': adnProfileTitle,
        'adnProfileDescription': adnProfileDescription,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final streak = json['streakDays'] as int? ?? 1;
    final best = json['bestStreakDays'] as int? ?? streak;

    return UserProfile(
      name: json['name'] as String? ?? 'Alex Rivers',
      level: json['level'] as int? ?? 1,
      streakDays: streak,
      bestStreakDays: best > streak ? best : streak,
      xpPoints: json['xpPoints'] as int? ?? 0,
      adnProfileTitle: json['adnProfileTitle'] as String? ?? 'Le Sprinter Ambitieux',
      adnProfileDescription: json['adnProfileDescription'] as String? ?? 'Tu excelles sur les défis courts et intenses. Ton pic d\'efficacité est atteint le matin.',
    );
  }
}

// Modèle objectif avec récompense XP dynamique
class MainGoal {
  final String id;
  final String title;
  final String subtitle;
  final String status;
  final double progress;
  final int stepsCompleted;
  final int stepsTotal;
  final int xpReward; // ⭐ Récompense d'expérience dynamique selon la complexité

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

  factory MainGoal.fromJson(Map<String, dynamic> json) {
    return MainGoal(
      id: json['id'] as String? ?? 'goal_1',
      title: json['title'] as String? ?? 'Objectif SMART',
      subtitle: json['subtitle'] as String? ?? 'En cours',
      status: json['status'] as String? ?? 'en_cours',
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      stepsCompleted: json['stepsCompleted'] as int? ?? 0,
      stepsTotal: json['stepsTotal'] as int? ?? 5,
      xpReward: json['xpReward'] as int? ?? 150,
    );
  }
}

// ── Statut d'une étape de la Journey Map ──────────────────
enum JourneyStepStatus {
  completed,  // ✅ Vert — déjà fait
  current,    // ▶️ Navy — en cours maintenant
  locked,     // 🔒 Gris — pas encore accessible
  reward,     // 🏆 Amber — récompense à débloquer
  final_goal, // 🏁 Gris clair — objectif final
}

// Modèle d'une étape de la Journey Map
class JourneyStep {
  final String id;
  final String title;
  final String description;
  final String? label;
  final JourneyStepStatus status;
  final bool isLeft;

  const JourneyStep({
    required this.id,
    required this.title,
    this.description = '',
    this.label,
    required this.status,
    this.isLeft = false,
  });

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

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'label': label,
        'status': status.name,
        'isLeft': isLeft,
      };

  factory JourneyStep.fromJson(Map<String, dynamic> json) {
    return JourneyStep(
      id: json['id'] as String? ?? '1',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      label: json['label'] as String?,
      status: JourneyStepStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => JourneyStepStatus.locked,
      ),
      isLeft: json['isLeft'] as bool? ?? false,
    );
  }
}

// Modèle du défi quotidien
class DailyChallenge {
  final String title;
  final String timeRemaining;
  final int xpReward;
  final bool hasStreakProtection;

  const DailyChallenge({
    required this.title,
    required this.timeRemaining,
    required this.xpReward,
    required this.hasStreakProtection,
  });

  DailyChallenge copyWith({
    String? title,
    String? timeRemaining,
    int? xpReward,
    bool? hasStreakProtection,
  }) {
    return DailyChallenge(
      title: title ?? this.title,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      xpReward: xpReward ?? this.xpReward,
      hasStreakProtection: hasStreakProtection ?? this.hasStreakProtection,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'timeRemaining': timeRemaining,
        'xpReward': xpReward,
        'hasStreakProtection': hasStreakProtection,
      };

  factory DailyChallenge.fromJson(Map<String, dynamic> json) {
    return DailyChallenge(
      title: json['title'] as String? ?? 'Défi Quotidien',
      timeRemaining: json['timeRemaining'] as String? ?? '4h',
      xpReward: json['xpReward'] as int? ?? 50,
      hasStreakProtection: json['hasStreakProtection'] as bool? ?? true,
    );
  }
}

// ── Modèle d'un Badge / Trophée ───────────────────────────
class UserBadge {
  final String id;
  final String title;
  final String description;
  final String icon;
  final bool isUnlocked;

  const UserBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.isUnlocked,
  });
}

// ── Données fictives initiales (mock data) ───────────
class MockData {
  static const user = UserProfile(
    name: 'Alex Rivers',
    level: 1,
    streakDays: 1,
    bestStreakDays: 5,
    xpPoints: 50,
    adnProfileTitle: 'Le Sprinter Ambitieux',
    adnProfileDescription: 'Tu excelles sur les défis courts et intenses. Ton pic d\'efficacité est atteint le matin.',
  );

  static const mainGoal = MainGoal(
    id: 'goal_1',
    title: '5k Marathon Fundations',
    subtitle: 'Niveau 1 : Discipline & Endurance',
    status: 'en_cours',
    progress: 0.20,
    stepsCompleted: 1,
    stepsTotal: 5,
    xpReward: 200,
  );

  static const journeySteps = [
    JourneyStep(
      id: '1',
      title: 'Validation Objectif SMART',
      description: 'Définir clairement l\'objectif, les critères mesurables et l\'échéance temporelle.',
      label: 'COMPLÉTÉ',
      status: JourneyStepStatus.completed,
      isLeft: false,
    ),
    JourneyStep(
      id: '2',
      title: 'Échauffement 10 min',
      description: 'Préparer le corps et l\'esprit par une routine courte de mise en route.',
      label: 'ÉTAPE ACTUELLE',
      status: JourneyStepStatus.current,
      isLeft: true,
    ),
    JourneyStep(
      id: '3',
      title: 'Course 2km',
      description: 'Maintenir un rythme régulier sans s\'essouffler prématurément.',
      label: 'VERROUILLÉ',
      status: JourneyStepStatus.locked,
      isLeft: false,
    ),
    JourneyStep(
      id: '4',
      title: 'Trophée de Maîtrise',
      description: 'Évaluer la régularité des efforts de la semaine.',
      label: 'RÉCOMPENSE',
      status: JourneyStepStatus.reward,
      isLeft: false,
    ),
    JourneyStep(
      id: '5',
      title: 'Validation Final 5k',
      description: 'Courir les 5 kilomètres d\'affilée pour valider l\'arc narratif.',
      label: 'OBJECTIF FINAL',
      status: JourneyStepStatus.final_goal,
      isLeft: false,
    ),
  ];

  static const dailyChallenge = DailyChallenge(
    title: '10 min de Respiration & Concentration',
    timeRemaining: '4h',
    xpReward: 50,
    hasStreakProtection: true,
  );

  static const badges = [
    UserBadge(
      id: 'b1',
      title: 'Premier Pas',
      description: 'Créé ton 1er objectif SMART',
      icon: '🚀',
      isUnlocked: true,
    ),
    UserBadge(
      id: 'b2',
      title: 'Flamboyance',
      description: 'Atteint une série de 7 jours',
      icon: '🔥',
      isUnlocked: false,
    ),
    UserBadge(
      id: 'b3',
      title: 'Maître SMART',
      description: 'Complété 5 objectifs SMART',
      icon: '🎯',
      isUnlocked: false,
    ),
    UserBadge(
      id: 'b4',
      title: 'Invincible',
      description: 'Utilisé une protection de série',
      icon: '🛡️',
      isUnlocked: true,
    ),
  ];
}
