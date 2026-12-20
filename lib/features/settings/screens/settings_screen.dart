import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/utils/suggestion_helper.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/storage_service.dart';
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
                onTap: () => context.push('/cancel-subscription'),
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
                icon: Icons.gavel_rounded,
                iconColor: const Color(0xFF3B82F6),
                title: AppStrings.isEn(context) ? 'Terms of Service' : 'Conditions Générales d\'Utilisation',
                subtitle: AppStrings.isEn(context) ? 'Legal notice & user terms' : 'CGU, règles & engagements',
                onTap: () => context.push('/terms-of-service'),
              ),
              const SizedBox(height: 8),
              _SettingsTile(
                icon: Icons.lightbulb_rounded,
                iconColor: const Color(0xFFF59E0B),
                title: AppStrings.isEn(context) ? 'Send Suggestion' : 'Envoyer une Suggestion',
                subtitle: AppStrings.isEn(context) ? 'Send feedback to goalifysmart@gmail.com' : 'Vos idées envoyées à goalifysmart@gmail.com',
                onTap: () => _showSuggestionDialog(context),
              ),
              const SizedBox(height: 8),
              _NotificationSettingsCard(goalProvider: goalProvider),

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

  void _showSuggestionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _SuggestionDialog(parentContext: context),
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

class _NotificationSettingsCard extends StatefulWidget {
  final GoalProvider goalProvider;

  const _NotificationSettingsCard({required this.goalProvider});

  @override
  State<_NotificationSettingsCard> createState() => _NotificationSettingsCardState();
}

class _NotificationSettingsCardState extends State<_NotificationSettingsCard> {
  int _hour = 20;
  int _minute = 0;
  String _frequency = 'daily';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  void _loadPrefs() async {
    final storage = await StorageService.init();
    if (mounted) {
      setState(() {
        _hour = storage.loadReminderHour();
        _minute = storage.loadReminderMinute();
        _frequency = storage.loadReminderFrequency();
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
    );

    if (picked != null) {
      setState(() {
        _hour = picked.hour;
        _minute = picked.minute;
      });
      await _saveAndReschedule();
    }
  }

  Future<void> _changeFrequency(String newFreq) async {
    setState(() => _frequency = newFreq);
    await _saveAndReschedule();
  }

  Future<void> _saveAndReschedule() async {
    final isEn = AppStrings.isEnRead(context);
    setState(() => _isLoading = true);
    try {
      final hasPermission = await NotificationService.ensureNotificationPermissionWithSettingsRedirect(
        context,
        isEn: isEn,
      );

      final storage = await StorageService.init();
      await storage.saveReminderTime(_hour, _minute);
      await storage.saveReminderFrequency(_frequency);

      if (hasPermission) {
        await NotificationService.scheduleDailyStreakReminder(
          streakDays: widget.goalProvider.user.streakDays,
          hour: _hour,
          minute: _minute,
          frequency: _frequency,
          isEn: isEn,
        );

        await NotificationService.scheduleSundayResetReminder(
          hour: 20,
          minute: 0,
          isEn: isEn,
        );

        if (mounted) {
          AppToast.showSuccess(
            context,
            isEn ? 'Reminder settings updated! 🔔' : 'Paramètres de rappels mis à jour ! 🔔',
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = AppStrings.isEn(context);
    final timeStr = '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';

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
              const Icon(Icons.notifications_active_rounded, color: Color(0xFFF97316), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEn ? 'REMINDER SETTINGS' : 'PARAMÈTRES DE RAPPEL',
                  style: AppTextStyles.title.copyWith(fontSize: 14, fontWeight: FontWeight.bold, color: context.textColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Heure du rappel
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEn ? 'Reminder Time:' : 'Heure du rappel :',
                style: AppTextStyles.bodyMd.copyWith(color: context.textColor, fontWeight: FontWeight.w600),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  side: const BorderSide(color: AppColors.secondary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                onPressed: _isLoading ? null : _pickTime,
                icon: const Icon(Icons.access_time_rounded, size: 16),
                label: Text(
                  timeStr,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Fréquence du rappel
          Text(
            isEn ? 'Frequency:' : 'Fréquence :',
            style: AppTextStyles.bodyMd.copyWith(color: context.textColor, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'daily',
                  label: Text(isEn ? 'Every Day' : 'Tous les jours'),
                  icon: const Icon(Icons.calendar_today_rounded, size: 15),
                ),
                ButtonSegment(
                  value: 'every_two_days',
                  label: Text(isEn ? 'Every 2 Days' : 'Tous les 2 jours'),
                  icon: const Icon(Icons.update_rounded, size: 15),
                ),
              ],
              selected: {_frequency},
              onSelectionChanged: _isLoading ? null : (newSelection) => _changeFrequency(newSelection.first),
            ),
          ),

          const SizedBox(height: 14),

          // Badge Rappel Obligatoire Dimanche
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.secondary, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEn
                        ? 'Mandatory Sunday Ritual at 8:00 PM (20:00) is automatically scheduled.'
                        : 'Rituel obligatoire du dimanche à 20h00 automatiquement maintenu.',
                    style: TextStyle(
                      color: context.textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
}

class _SuggestionDialog extends StatefulWidget {
  final BuildContext parentContext;

  const _SuggestionDialog({required this.parentContext});

  @override
  State<_SuggestionDialog> createState() => _SuggestionDialogState();
}

class _SuggestionDialogState extends State<_SuggestionDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _showEmptyError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _showEmptyError = true);
      return;
    }

    final isEn = AppStrings.isEnRead(context);
    Navigator.pop(context);

    await SuggestionHelper.sendSuggestionEmail(
      widget.parentContext,
      rawMessage: text,
      isEn: isEn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = AppStrings.isEn(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: context.cardColor,
      title: Row(
        children: [
          const Icon(Icons.lightbulb_rounded, color: AppColors.secondary, size: 22),
          const SizedBox(width: 8),
          Text(
            isEn ? 'Send Suggestion' : 'Envoyer une Suggestion',
            style: TextStyle(color: context.textColor, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn
                ? 'Opens your email app addressed to ${SuggestionHelper.supportEmail}'
                : 'Ouvre votre application e-mail vers ${SuggestionHelper.supportEmail}',
            style: TextStyle(color: context.subtitleColor, fontSize: 12),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLines: 4,
            onChanged: (_) {
              if (_showEmptyError) setState(() => _showEmptyError = false);
            },
            style: TextStyle(color: context.textColor),
            decoration: InputDecoration(
              hintText: isEn
                  ? 'Write your suggestion here...'
                  : 'Écrivez votre idée ou remarque ici...',
              hintStyle: TextStyle(color: context.subtitleColor, fontSize: 13),
              errorText: _showEmptyError
                  ? (isEn ? 'Please write a message first.' : 'Veuillez écrire un message.')
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(context)),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: _submit,
          icon: const Icon(Icons.send_rounded, size: 16),
          label: Text(
            isEn ? 'Send' : 'Envoyer',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
