import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/localization/locale_provider.dart';
import '../../dashboard/models/dashboard_models.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        final user = goalProvider.user;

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
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.onBackground),
              onPressed: () => context.go('/dashboard'),
            ),
            title: Text(
              'Réglages',
              style: AppTextStyles.title.copyWith(color: AppColors.onBackground),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ── En-tête Profil Utilisateur ───────────────────────────
              _buildProfileHeader(user),

              const SizedBox(height: 24),

              // ── Section 1 : Abonnements ──────────────────────────────
              Text(
                'ABONNEMENTS & OFFRES',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _SettingsTile(
                icon: Icons.diamond_rounded,
                iconColor: const Color(0xFFD97706),
                title: 'Plans & Abonnements Premium',
                subtitle: 'Découvrez nos offres, 7j gratuits & protégez votre progression',
                onTap: () => context.push('/paywall'),
              ),
              const SizedBox(height: 8),
              _SettingsTile(
                icon: Icons.cancel_outlined,
                iconColor: AppColors.error,
                title: 'Résiliation de l\'abonnement',
                subtitle: 'Gérer ou annuler votre abonnement actif',
                onTap: () => _showCancelSubscriptionDialog(context),
              ),
              const SizedBox(height: 8),
              _SettingsTile(
                icon: Icons.privacy_tip_rounded,
                iconColor: const Color(0xFF10B981),
                title: 'Politique de Confidentialité',
                subtitle: 'Protection des données, RGPD & droits',
                onTap: () => context.push('/privacy-policy'),
              ),

              const SizedBox(height: 24),

              // ── Section 2 : Mode d'Affichage & Système ───────────────
              Text(
                'APPARENCE & THÈME',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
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
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.outline),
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
                            const Icon(Icons.brightness_6_rounded, color: AppColors.primary, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              'Mode d\'affichage',
                              style: AppTextStyles.title.copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text('Système'),
                                icon: Icon(Icons.phone_android_rounded, size: 15),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text('Clair'),
                                icon: Icon(Icons.light_mode_rounded, size: 15),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text('Sombre'),
                                icon: Icon(Icons.dark_mode_rounded, size: 15),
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
                            const Icon(Icons.language_rounded, color: AppColors.primary, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              'Langue de l\'application & Mentor',
                              style: AppTextStyles.title.copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                value: 'system',
                                label: Text('Système'),
                                icon: Icon(Icons.phone_android_rounded, size: 15),
                              ),
                              ButtonSegment(
                                value: 'fr',
                                label: Text('Français'),
                                icon: Text('🇫🇷', style: TextStyle(fontSize: 14)),
                              ),
                              ButtonSegment(
                                value: 'en',
                                label: Text('English'),
                                icon: Text('🇬🇧', style: TextStyle(fontSize: 14)),
                              ),
                            ],
                            selected: {localeProvider.languageCode},
                            onSelectionChanged: (newSelection) {
                              localeProvider.setLanguageCode(newSelection.first);
                              AppToast.showSuccess(
                                context,
                                newSelection.first == 'en' ? 'Language switched to English!' : 'Langue modifiée en Français !',
                              );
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
                'COMPTE & ACCÈS',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _SettingsTile(
                icon: Icons.switch_account_rounded,
                iconColor: AppColors.accentPurple,
                title: 'Changer de compte',
                subtitle: 'Se connecter avec un autre profil',
                onTap: () async {
                  await goalProvider.logout();
                  if (context.mounted) context.go('/login');
                },
              ),
              const SizedBox(height: 8),
              _SettingsTile(
                icon: Icons.logout_rounded,
                iconColor: AppColors.error,
                title: 'Déconnexion',
                subtitle: 'Se déconnecter de Goalify',
                isDestructive: true,
                onTap: () => _showLogoutDialog(context, goalProvider),
              ),

              const SizedBox(height: 40),

              // Version info
              Center(
                child: Text(
                  'Goalify v1.0.0 • Mode Sanctuaire',
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant.withOpacity(0.6),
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
  Widget _buildProfileHeader(UserProfile user) {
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
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: AppColors.surfaceVariant,
              border: Border.all(color: AppColors.accentPurple.withOpacity(0.3), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                'Assets/Dashboard (Acceuil°.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(
                    user.name.isNotEmpty ? user.name.substring(0, 1) : 'A',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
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
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Élève Goalify • Niveau ${user.level}',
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
        title: const Text('Résiliation de l\'abonnement'),
        content: const Text(
          'Votre abonnement restera actif jusqu\'à la fin de la période de facturation en cours. Souhaitez-vous confirmer la résiliation ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Conserver l\'abonnement'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              AppToast.showInfo(context, 'Demande de résiliation enregistrée.');
            },
            child: const Text('Confirmer la résiliation', style: TextStyle(color: Colors.red)),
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
        title: const Text('Se déconnecter ?'),
        content: const Text('Voulez-vous vraiment vous déconnecter de Goalify ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            child: const Text('Déconnexion', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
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
            color: isDestructive ? AppColors.error : AppColors.onBackground,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant, fontSize: 11),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.onSurfaceVariant),
      ),
    );
  }
}
