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
              'Profil & ADN Goal-Setter',
              style: AppTextStyles.title.copyWith(color: AppColors.onBackground),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── En-tête Utilisateur ───────────────────────
              _buildUserHeader(user),

              const SizedBox(height: 16),

              // ── Carte Progression Niveau & XP ─────────────
              _buildXpLevelCard(user),

              const SizedBox(height: 16),

              // ── Grille 2x2 Statistiques Clés ─────────────
              _buildStatsGrid(user, completedCount, activeGoal),

              const SizedBox(height: 20),

              // ── Carte Profil ADN Goal-Setter ──────────────
              _buildAdnProfileCard(user),

              const SizedBox(height: 20),

              // ── Trophées & Badges ─────────────────────────
              _buildBadgesSection(allGoals.length, user.streakDays, completedCount),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // ── 1. En-tête Utilisateur ────────────────────────────────
  Widget _buildUserHeader(UserProfile user) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.primary,
            child: Text(
              user.name.isNotEmpty ? user.name.substring(0, 1) : 'A',
              style: const TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold),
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
                      const Icon(Icons.bolt, color: AppColors.secondary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Niveau ${user.level} • ${user.adnProfileTitle}',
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

  // ── 2. Progression XP & Niveau ────────────────────────────
  Widget _buildXpLevelCard(UserProfile user) {
    final currentXpInLevel = user.xpInCurrentLevel;
    final remainingForNext = 100 - currentXpInLevel;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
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
                ),
              ),
              Text(
                '${user.xpPoints} XP Total',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: user.levelProgress,
              minHeight: 10,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
            ),
          ),
          const SizedBox(height: 8),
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

  // ── 3. Grille de Statistiques (2x2) ────────────────────────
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
                color: const Color(0xFFEA580C),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: '🎯',
                title: 'Objectifs Réussis',
                value: '$completedGoals complétés',
                subValue: 'Méthode SMART',
                color: const Color(0xFF166534),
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

  // ── 4. Carte Profil ADN Goal-Setter ───────────────────────
  Widget _buildAdnProfileCard(UserProfile user) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'PROFIL IA ADN',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.auto_awesome, color: AppColors.secondary, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            user.adnProfileTitle,
            style: AppTextStyles.headlineSm.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            user.adnProfileDescription,
            style: AppTextStyles.bodyMd.copyWith(
              color: Colors.white.withOpacity(0.85),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.psychology, color: AppColors.secondary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Conseil IA : Fixez vos objectifs SMART le dimanche soir pour augmenter votre taux de réussite de +40%.',
                    style: AppTextStyles.bodySm.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 5. Trophées & Badges ──────────────────────────────────
  Widget _buildBadgesSection(int totalGoals, int streakDays, int completedGoals) {
    final badges = [
      UserBadge(
        id: 'b1',
        title: 'Premier Pas',
        description: 'Créé ton 1er objectif SMART',
        icon: '🚀',
        isUnlocked: totalGoals >= 1,
      ),
      UserBadge(
        id: 'b2',
        title: 'Série de Feu',
        description: 'Série de 7 jours consécutifs',
        icon: '🔥',
        isUnlocked: streakDays >= 7,
      ),
      UserBadge(
        id: 'b3',
        title: 'Maître SMART',
        description: 'Complété 3 objectifs SMART',
        icon: '🎯',
        isUnlocked: completedGoals >= 3,
      ),
      UserBadge(
        id: 'b4',
        title: 'Invincible',
        description: 'Protection de série active',
        icon: '🛡️',
        isUnlocked: true,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'BADGES & TROPHÉES',
          style: AppTextStyles.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: badges.length,
          itemBuilder: (context, index) {
            final badge = badges[index];
            return Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: badge.isUnlocked ? AppColors.surface : AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: badge.isUnlocked ? AppColors.outline : AppColors.outlineVariant,
                ),
              ),
              child: Row(
                children: [
                  Opacity(
                    opacity: badge.isUnlocked ? 1.0 : 0.4,
                    child: Text(badge.icon, style: const TextStyle(fontSize: 26)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          badge.title,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSm.copyWith(
                            color: badge.isUnlocked ? AppColors.onBackground : AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          badge.description,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.outline),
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
