import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../dashboard/models/dashboard_models.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        final user = goalProvider.user;
        final allGoals = goalProvider.allGoals;
        final completedCount = allGoals.where((g) => g.status == 'complete').length;
        final activeGoal = goalProvider.mainGoal;
        final activityMap = goalProvider.activityHistory;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppColors.outline),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.onBackground),
              onPressed: () => context.go('/dashboard'),
            ),
            title: Text(
              'Profil & Statistiques',
              style: AppTextStyles.title.copyWith(color: AppColors.onBackground),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildUserHeader(user),
              const SizedBox(height: 16),
              _buildXpLevelCard(user),
              const SizedBox(height: 16),
              _buildStatsGrid(user, completedCount, activeGoal),
              const SizedBox(height: 20),

              // ── Calendrier d'activité & Streak Style GitHub ────────────────
              _buildStreakContributionCalendar(activityMap),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserHeader(UserProfile user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceVariant,
              border: Border.all(color: AppColors.accentPurple.withOpacity(0.3), width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'Assets/Renard mascotte en hoodie violet.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(
                    user.name.isNotEmpty ? user.name.substring(0, 1) : 'A',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: AppTextStyles.headlineSm.copyWith(
                    color: AppColors.onBackground,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt_rounded, color: AppColors.secondary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Niveau ${user.level} • Élève Goalify',
                        style: AppTextStyles.labelSm.copyWith(
                          color: const Color(0xFFB45309),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXpLevelCard(UserProfile user) {
    final currentXpInLevel = user.xpInCurrentLevel;
    final remainingForNext = 100 - currentXpInLevel;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PROGRESSION NIVEAU ${user.level}',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${user.xpPoints} XP Total',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: user.levelProgress,
              minHeight: 12,
              backgroundColor: AppColors.surfaceContainerLow,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$currentXpInLevel / 100 XP',
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onBackground,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Encore $remainingForNext XP pour le Niveau ${user.level + 1} !',
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(UserProfile user, int completedGoals, MainGoal activeGoal) {
    final activeProgressPercent = (activeGoal.progress * 100).round();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: '🔥',
                title: 'Série Actuelle',
                value: '${user.streakDays} jours',
                subValue: 'Record : ${user.bestStreakDays} jours',
                color: const Color(0xFFF97316),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: '🎯',
                title: 'Objectifs Réussis',
                value: '$completedGoals complétés',
                subValue: 'Méthode SMART',
                color: AppColors.tertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: '⭐',
                title: 'Points XP',
                value: '${user.xpPoints} XP',
                subValue: 'Total accumulé',
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: '⚡',
                title: 'Objectif Actif',
                value: '$activeProgressPercent%',
                subValue: '${activeGoal.stepsCompleted}/${activeGoal.stepsTotal} étapes',
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── CALENDRIER DE STREAK & ACTIVITÉ (STYLE GITHUB HEATMAP) ──────────
  Widget _buildStreakContributionCalendar(Map<String, int> activityMap) {
    final now = DateTime.now();
    // Génère les 60 derniers jours (8 semaines)
    final daysList = List.generate(56, (index) {
      return now.subtract(Duration(days: 55 - index));
    });

    int totalValidations = activityMap.values.fold(0, (sum, count) => sum + count);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🔥', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CALENDRIER DE DISCIPLINE',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.primary,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$totalValidations étape${totalValidations > 1 ? 's' : ''} validée${totalValidations > 1 ? 's' : ''} sur les 8 dernières semaines',
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // En-tête Jours de la Semaine
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _DayLabel('L'), _DayLabel('M'), _DayLabel('M'),
              _DayLabel('J'), _DayLabel('V'), _DayLabel('S'), _DayLabel('D'),
            ],
          ),

          const SizedBox(height: 8),

          // Grille Heatmap 8 semaines x 7 jours
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: daysList.length,
            itemBuilder: (context, index) {
              final date = daysList[index];
              final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
              final count = activityMap[dateStr] ?? 0;
              final isToday = index == daysList.length - 1;

              final Color squareColor = switch (count) {
                0 => AppColors.surfaceContainerLow,
                1 => const Color(0xFFA7F3D0), // Vert clair
                2 => const Color(0xFF34D399), // Vert moyen
                _ => AppColors.tertiary,       // Vert intense (3+ validations)
              };

              return Container(
                decoration: BoxDecoration(
                  color: squareColor,
                  borderRadius: BorderRadius.circular(6),
                  border: isToday
                      ? Border.all(color: AppColors.primary, width: 2)
                      : Border.all(color: AppColors.outline.withOpacity(0.5)),
                ),
                child: Tooltip(
                  message: '$dateStr : $count étape(s) validée(s)',
                  child: const SizedBox(),
                ),
              );
            },
          ),

          const SizedBox(height: 14),

          // Légende des couleurs
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Moins ', style: AppTextStyles.bodySm.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant)),
              _LegendSquare(color: AppColors.surfaceContainerLow),
              _LegendSquare(color: const Color(0xFFA7F3D0)),
              _LegendSquare(color: const Color(0xFF34D399)),
              _LegendSquare(color: AppColors.tertiary),
              Text(' Plus', style: AppTextStyles.bodySm.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  final String label;
  const _DayLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      child: Center(
        child: Text(
          label,
          style: AppTextStyles.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _LegendSquare extends StatelessWidget {
  final Color color;
  const _LegendSquare({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String title;
  final String value;
  final String subValue;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.title.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            subValue,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
