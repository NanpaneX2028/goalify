import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/app_toast.dart';
import '../../dashboard/models/dashboard_models.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        final user = goalProvider.user;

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
              icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: context.textColor),
              onPressed: () => context.go('/dashboard'),
            ),
            title: Text(
              AppStrings.settingsTitle(context),
              style: AppTextStyles.title.copyWith(color: context.textColor),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ── En-tête Profil Utilisateur ───────────────────────────
              _buildProfileHeader(context, user),

              const SizedBox(height: 24),

              // ── Section 1 : Abonnements ──────────────────────────────
              Text(
                AppStrings.subscriptionsOffers(context),
                style: AppTextStyles.labelSm.copyWith(
                  color: context.subtitleColor,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _SettingsTile(
                icon: Icons.diamond_rounded,
                iconColor: const Color(0xFFD97706),
                title: AppStrings.premiumPlans(context),
                subtitle: AppStrings.premiumPlansSub(context),
                onTap: () => context.push('/paywall'),
              ),
              const SizedBox(height: 8),
              _SettingsTile(
                icon: Icons.cancel_outlined,
                iconColor: AppColors.error,
                title: AppStrings.cancelSub(context),
                subtitle: AppStrings.cancelSubTitle(context),
                onTap: () => _showCancelSubscriptionDialog(context),
              ),
              const SizedBox(height: 8),
              _SettingsTile(
                icon: Icons.privacy_tip_rounded,
                iconColor: const Color(0xFF10B981),
                title: AppStrings.privacyPolicy(context),
                subtitle: AppStrings.privacyPolicySub(context),
                onTap: () => context.push('/privacy-policy'),
              ),
              const SizedBox(height: 8),
              _SettingsTile(
                icon: Icons.notifications_active_rounded,
                iconColor: const Color(0xFFF97316),
                title: 'Rappels de Série & Focus Matinal',
                subtitle: 'Notifications à 09h00, 20h00 & Dimanche 19h00',
                onTap: () async {
                  await NotificationService.scheduleDailyStreakReminder(
                    streakDays: goalProvider.user.streakDays,
                  );
                  await NotificationService.scheduleMorningFocusReminder(
                    goalTitle: goalProvider.mainGoal.title,
                  );
                  if (context.mounted) {
                    AppToast.showSuccess(context, 'Rappels automatiques reprogrammés ! 🔔');
                  }
                },
              ),

              const SizedBox(height: 24),

              // ── Section 2 : Mode d'Affichage & Système ───────────────
              Text(
                AppStrings.appearanceTheme(context),
                style: AppTextStyles.labelSm.copyWith(
                  color: context.subtitleColor,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.brightness_6_rounded, color: context.textColor, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              AppStrings.displayMode(context),
                              style: AppTextStyles.title.copyWith(fontSize: 14, fontWeight: FontWeight.bold, color: context.textColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text(AppStrings.systemMode(context)),
                                icon: const Icon(Icons.phone_android_rounded, size: 15),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text(AppStrings.lightMode(context)),
                                icon: const Icon(Icons.light_mode_rounded, size: 15),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text(AppStrings.darkMode(context)),
                                icon: const Icon(Icons.dark_mode_rounded, size: 15),
                              ),
                            ],
                            selected: {themeProvider.themeMode},
                            onSelectionChanged: (newSelection) {
                              themeProvider.setThemeMode(newSelection.first);
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // ── Langue de l'application ─────────────────────────────
              Consumer<LocaleProvider>(
                builder: (context, localeProvider, child) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.language_rounded, color: context.textColor, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              AppStrings.languageRegion(context),
                              style: AppTextStyles.title.copyWith(fontSize: 14, fontWeight: FontWeight.bold, color: context.textColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            segments: [
                              ButtonSegment(
                                value: 'system',
                                label: Text(AppStrings.systemMode(context)),
                                icon: const Icon(Icons.phone_android_rounded, size: 15),
                              ),
                              const ButtonSegment(
                                value: 'fr',
                                label: Text('Français'),
                                icon: Text('🇫🇷', style: TextStyle(fontSize: 14)),
                              ),
                              const ButtonSegment(
                                value: 'en',
                                label: Text('English'),
                                icon: Text('🇬🇧', style: TextStyle(fontSize: 14)),
                              ),
                            ],
                            selected: {localeProvider.languageCode},
                            onSelectionChanged: (newSelection) async {
                              final selected = newSelection.first;
                              await localeProvider.setLanguageCode(selected);
                              if (context.mounted) {
                                AppToast.showSuccess(
                                  context,
                                  AppStrings.languageChangedToast(context, selected),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // ── Section 3 : Compte & Sécurité ────────────────────────
              Text(
                AppStrings.accountAccess(context),
                style: AppTextStyles.labelSm.copyWith(
                  color: context.subtitleColor,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _SettingsTile(
                icon: Icons.switch_account_rounded,
                iconColor: AppColors.accentPurple,
                title: AppStrings.switchAccount(context),
                subtitle: AppStrings.switchAccountSub(context),
                onTap: () async {
                  await goalProvider.logout();
                  if (context.mounted) context.go('/login');
                },
              ),
              const SizedBox(height: 8),
              _SettingsTile(
                icon: Icons.logout_rounded,
                iconColor: AppColors.error,
                title: AppStrings.logout(context),
                subtitle: AppStrings.logoutSub(context),
                isDestructive: true,
                onTap: () => _showLogoutDialog(context, goalProvider),
              ),

              const SizedBox(height: 40),

              // Version info
              Center(
                child: Text(
                  AppStrings.versionFooter(context),
                  style: AppTextStyles.bodySm.copyWith(
                    color: context.subtitleColor,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Header Profil ───────────────────────────────────────────────────
  Widget _buildProfileHeader(BuildContext context, UserProfile user) {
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
          SizedBox(
            width: 56,
            height: 56,
            child: Image.asset(
              'Assets/Dashboard (Acceuil°.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Center(
                child: Text(
                  user.name.isNotEmpty ? user.name.substring(0, 1) : 'A',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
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
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.studentLevelRole(context, user.level),
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelSubscriptionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.cancelSub(ctx)),
        content: Text(AppStrings.cancelSubContent(ctx)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.keepSub(ctx)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              AppToast.showInfo(context, AppStrings.cancelSubSuccessToast(context));
            },
            child: Text(AppStrings.confirmCancelSub(ctx), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, GoalProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.logoutDialogTitle(ctx)),
        content: Text(AppStrings.logoutDialogContent(ctx)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(ctx)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            child: Text(AppStrings.logout(ctx), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: AppTextStyles.title.copyWith(
            color: isDestructive ? AppColors.error : context.textColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor, fontSize: 11),
        ),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.subtitleColor),
      ),
    );
  }
}
