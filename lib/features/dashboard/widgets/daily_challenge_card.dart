import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/dashboard_models.dart';

class DailyChallengeCard extends StatelessWidget {
  final DailyChallenge challenge;
  final bool isCompleted;
  final VoidCallback? onComplete;

  const DailyChallengeCard({
    super.key,
    required this.challenge,
    required this.isCompleted,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isCompleted ? const Color(0xFF86EFAC) : AppColors.outline),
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
          // Header Row: Label + Timer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  AppStrings.dailyChallengeBadge(context),
                  style: AppTextStyles.labelSm.copyWith(
                    color: const Color(0xFFB45309),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCompleted ? Icons.check_circle_rounded : Icons.access_time_rounded,
                      color: isCompleted ? AppColors.tertiary : AppColors.onSurfaceVariant,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isCompleted
                            ? AppStrings.dailyChallengeCompleted(context)
                            : AppStrings.dailyChallengeRemaining(context, challenge.timeRemaining),
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm.copyWith(
                          color: isCompleted ? AppColors.tertiary : AppColors.onSurfaceVariant,
                          fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Title
          Text(
            challenge.title,
            style: AppTextStyles.headlineSm.copyWith(
              color: AppColors.onBackground,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 14),

          // Footer Row: Badges + Action Buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _ChipBadge(
                icon: isCompleted ? Icons.check_rounded : Icons.bolt_rounded,
                label: isCompleted
                    ? AppStrings.dailyChallengeEarned(context, challenge.xpReward)
                    : '+${challenge.xpReward} XP',
                iconColor: const Color(0xFFB45309),
                textColor: AppColors.onBackground,
                bgColor: const Color(0xFFFEF3C7),
              ),
              if (challenge.hasStreakProtection)
                _ChipBadge(
                  icon: Icons.shield_outlined,
                  label: AppStrings.streakShield(context),
                  iconColor: AppColors.accentPurple,
                  textColor: AppColors.onBackground,
                  bgColor: const Color(0xFFF3E8FF),
                ),
              if (!isCompleted)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: onComplete,
                  child: Text(
                    AppStrings.completeAction(context),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_rounded, color: Color(0xFF166534), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        AppStrings.accomplishedUpper(context),
                        style: const TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              GestureDetector(
                onTap: () => context.push('/create-goal'),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChipBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final Color bgColor;

  const _ChipBadge({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
