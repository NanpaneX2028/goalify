import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_strings.dart';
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
          backgroundColor: context.bgColor,
          appBar: AppBar(
            backgroundColor: context.cardColor,
            elevation: 0,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: context.borderColor),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new, size: 18, color: context.textColor),
              onPressed: () => context.go('/dashboard'),
            ),
            title: Text(
              AppStrings.profileStatsTitle(context),
              style: AppTextStyles.title.copyWith(color: context.textColor),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildUserHeader(context, user),
              const SizedBox(height: 16),
              _buildXpLevelCard(context, user),
              const SizedBox(height: 16),
              _buildStatsGrid(context, user, completedCount, activeGoal),
              const SizedBox(height: 20),

              // ── Calendrier d'activité & Streak Style GitHub (Aligné) ───────
              _buildStreakContributionCalendar(context, activityMap),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserHeader(BuildContext context, UserProfile user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.borderColor),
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
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: context.containerLowColor,
              border: Border.all(color: AppColors.accentPurple.withOpacity(0.3), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'Assets/Dashboard (Acceuil°.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(
                    user.name.isNotEmpty ? user.name.substring(0, 1) : 'A',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: context.textColor),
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
                    color: context.textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.isDarkMode ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt_rounded, color: AppColors.secondary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        AppStrings.levelBadge(context, user.level),
                        style: AppTextStyles.labelSm.copyWith(
                          color: context.isDarkMode ? AppColors.secondary : const Color(0xFFB45309),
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

  Widget _buildXpLevelCard(BuildContext context, UserProfile user) {
    final currentXpInLevel = user.xpInCurrentLevel;
    final remainingForNext = 100 - currentXpInLevel;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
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
                AppStrings.levelProgression(context, user.level),
                style: AppTextStyles.labelSm.copyWith(
                  color: context.isDarkMode ? AppColors.secondary : AppColors.primary,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                AppStrings.totalXpBadge(context, user.xpPoints),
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
              backgroundColor: context.containerLowColor,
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
                  color: context.textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                AppStrings.xpToNextLevel(context, remainingForNext, user.level + 1),
                style: AppTextStyles.bodySm.copyWith(
                  color: context.subtitleColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, UserProfile user, int completedGoals, MainGoal activeGoal) {
    final activeProgressPercent = (activeGoal.progress * 100).round();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                imagePath: user.streakDays > 0
                    ? 'Assets/Icône de flamme ardente en 3D.png'
                    : 'Assets/Icône de flamme argentée en 3D.png',
                title: AppStrings.currentStreak(context),
                value: AppStrings.daysCount(context, user.streakDays),
                subValue: AppStrings.bestStreakSub(context, user.bestStreakDays),
                color: user.streakDays > 0 ? const Color(0xFFF97316) : context.subtitleColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                imagePath: 'Assets/Cible brillante avec fléchette dorée.png',
                title: AppStrings.completedGoals(context),
                value: AppStrings.completedGoalsValue(context, completedGoals),
                subValue: AppStrings.smartMethodTag(context),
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
                title: AppStrings.xpPoints(context),
                value: '${user.xpPoints} XP',
                subValue: AppStrings.totalEarned(context),
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: '⚡',
                title: AppStrings.activeGoal(context),
                value: '$activeProgressPercent%',
                subValue: AppStrings.stepsProgressCount(context, activeGoal.stepsCompleted, activeGoal.stepsTotal),
                color: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── CALENDRIER DE STREAK & ACTIVITÉ ALIGNÉ SUR LES JOURS EXACTS (L ➔ D) ──
  Widget _buildStreakContributionCalendar(BuildContext context, Map<String, int> activityMap) {
    final now = DateTime.now();

    final int daysFromMonday = now.weekday - 1;
    final DateTime startMonday = now.subtract(Duration(days: daysFromMonday + 49));

    final daysList = List.generate(56, (index) {
      return startMonday.add(Duration(days: index));
    });

    int totalValidations = activityMap.values.fold(0, (sum, count) => sum + count);
    final dayInitials = AppStrings.weekDayInitials(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.borderColor),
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
              Image.asset('Assets/Icône de flamme ardente en 3D.png', width: 24, height: 24, fit: BoxFit.contain),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.disciplineCalendar(context),
                      style: AppTextStyles.labelSm.copyWith(
                        color: context.isDarkMode ? AppColors.secondary : AppColors.primary,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      AppStrings.validationSummary(context, totalValidations),
                      style: AppTextStyles.bodySm.copyWith(
                        color: context.subtitleColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: dayInitials.map((d) => _DayLabel(d)).toList(),
          ),

          const SizedBox(height: 8),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: daysList.length,
            itemBuilder: (ctx, index) {
              final date = daysList[index];
              final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
              final count = activityMap[dateStr] ?? 0;
              final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
              final isFuture = date.isAfter(now);

              final Color squareColor = isFuture
                  ? context.containerLowColor.withOpacity(0.3)
                  : switch (count) {
                      0 => context.containerLowColor,
                      1 => const Color(0xFFA7F3D0),
                      2 => const Color(0xFF34D399),
                      _ => AppColors.tertiary,
                    };

              return Container(
                decoration: BoxDecoration(
                  color: squareColor,
                  borderRadius: BorderRadius.circular(6),
                  border: isToday
                      ? Border.all(color: AppColors.secondary, width: 2)
                      : Border.all(color: context.borderColor.withOpacity(0.5)),
                ),
                child: Tooltip(
                  message: AppStrings.calendarTooltip(context, dateStr, count),
                  child: const SizedBox(),
                ),
              );
            },
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(AppStrings.less(context), style: AppTextStyles.bodySm.copyWith(fontSize: 10, color: context.subtitleColor)),
              _LegendSquare(color: context.containerLowColor),
              const _LegendSquare(color: Color(0xFFA7F3D0)),
              const _LegendSquare(color: Color(0xFF34D399)),
              const _LegendSquare(color: AppColors.tertiary),
              Text(AppStrings.more(context), style: AppTextStyles.bodySm.copyWith(fontSize: 10, color: context.subtitleColor)),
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
            color: context.subtitleColor,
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
  final String? imagePath;
  final String? icon;
  final String title;
  final String value;
  final String subValue;
  final Color color;

  const _StatCard({
    this.imagePath,
    this.icon,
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
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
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
              if (imagePath != null)
                Image.asset(imagePath!, width: 20, height: 20, fit: BoxFit.contain)
              else if (icon != null)
                Text(icon!, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm.copyWith(
                    color: context.subtitleColor,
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
              color: context.subtitleColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
