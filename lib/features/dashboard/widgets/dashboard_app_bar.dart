import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/dashboard_models.dart';

class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final UserProfile user;

  const DashboardAppBar({super.key, required this.user});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final bool isStreakActive = user.streakDays > 0;

    return Container(
      color: context.bgColor,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 6,
        left: 16,
        right: 16,
        bottom: 6,
      ),
      child: Row(
        children: [
          // Mascot Avatar with soft glow ring
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: context.cardColor,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentPurple.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(color: AppColors.accentPurple.withOpacity(0.3), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                user.streakDays == 0 ? 'Assets/Dashboard(streak 0j).png' : 'Assets/Dashboard (Acceuil°.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(
                    user.name.isNotEmpty ? user.name.substring(0, 1) : 'A',
                    style: TextStyle(fontWeight: FontWeight.bold, color: context.textColor),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // User Greeting & Level Badge
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      AppStrings.greeting(context, user.name),
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(
                        color: context.textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        AppStrings.levelShort(context, user.level),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                Text(
                  AppStrings.keepGoing(context),
                  style: AppTextStyles.bodySm.copyWith(
                    color: context.subtitleColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Gamified Stat Pills (Streak 🔥 active/inactive & XP ⭐)
          _GamifiedStatPill(
            imagePath: isStreakActive
                ? 'Assets/Icône de flamme ardente en 3D.png'
                : 'Assets/Icône de flamme argentée en 3D.png',
            value: AppStrings.streakShort(context, user.streakDays),
            color: isStreakActive ? const Color(0xFFF97316) : context.subtitleColor,
            bgColor: isStreakActive
                ? (context.isDarkMode ? const Color(0xFF431407) : const Color(0xFFFFF7ED))
                : context.containerLowColor,
          ),
          const SizedBox(width: 6),
          _GamifiedStatPill(
            icon: '⭐',
            value: '${user.xpPoints}',
            color: AppColors.secondary,
            bgColor: context.isDarkMode ? const Color(0xFF451A03) : const Color(0xFFFFFBEB),
          ),
        ],
      ),
    );
  }
}

class _GamifiedStatPill extends StatelessWidget {
  final String? imagePath;
  final String? icon;
  final String value;
  final Color color;
  final Color bgColor;

  const _GamifiedStatPill({
    this.imagePath,
    this.icon,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (imagePath != null)
            Image.asset(imagePath!, width: 18, height: 18, fit: BoxFit.contain)
          else if (icon != null)
            Text(icon!, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(
            value,
            style: AppTextStyles.labelMd.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
