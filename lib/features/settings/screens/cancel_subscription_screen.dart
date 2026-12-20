import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/suggestion_helper.dart';
import '../../../core/widgets/app_toast.dart';

enum _CancelReason {
  tooExpensive,
  noTime,
  goalsReached,
  missingFeatures,
  technicalIssue,
  other,
}

class CancelSubscriptionScreen extends StatefulWidget {
  const CancelSubscriptionScreen({super.key});

  @override
  State<CancelSubscriptionScreen> createState() =>
      _CancelSubscriptionScreenState();
}

class _CancelSubscriptionScreenState extends State<CancelSubscriptionScreen> {
  int _step = 0; // 0: stats/loss recap, 1: survey, 2: counter-offer, 3: final store cancel
  _CancelReason? _selectedReason;
  final TextEditingController _feedbackController = TextEditingController();
  bool _isApplyingAction = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _keepSubscriptionAndExit({String? customToast}) {
    final isEn = AppStrings.isEnRead(context);
    AppToast.showXp(
      context,
      customToast ??
          (isEn
              ? 'Wise choice! Your streak and Master Mentor stay by your side.'
              : 'Sage décision ! Ta série et ton Maître Stratège restent à tes côtés.'),
      title: isEn ? 'Momentum protected' : 'Élan préservé',
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/settings');
    }
  }

  Future<void> _activateLightRhythm() async {
    if (_isApplyingAction) return;
    final isEn = AppStrings.isEnRead(context);
    setState(() => _isApplyingAction = true);
    try {
      final storage = await StorageService.init();
      final hour = storage.loadReminderHour();
      final minute = storage.loadReminderMinute();
      await storage.saveReminderFrequency('every_two_days');

      if (!mounted) return;
      final goalProvider = context.read<GoalProvider>();
      await NotificationService.scheduleDailyStreakReminder(
        streakDays: goalProvider.user.streakDays,
        hour: hour,
        minute: minute,
        frequency: 'every_two_days',
        isEn: isEn,
      );

      if (!mounted) return;
      _keepSubscriptionAndExit(
        customToast: isEn
            ? 'Light rhythm enabled (every 2 days). Take it easy without losing your streak!'
            : 'Rythme allégé activé (tous les 2 jours). Avance à ton rythme sans perdre ta série !',
      );
    } finally {
      if (mounted) setState(() => _isApplyingAction = false);
    }
  }

  Future<void> _sendReasonFeedback() async {
    final isEn = AppStrings.isEnRead(context);
    final reasonLabel = _reasonTitle(_selectedReason, isEn);
    final extra = _feedbackController.text.trim();
    final body = extra.isNotEmpty
        ? (isEn
            ? 'Reason: $reasonLabel\n\nDetails:\n$extra'
            : 'Motif : $reasonLabel\n\nDétails :\n$extra')
        : (isEn ? 'Reason: $reasonLabel' : 'Motif : $reasonLabel');

    await SuggestionHelper.sendSuggestionEmail(
      context,
      rawMessage: body,
      subject: isEn
          ? 'Goalify Subscription Feedback'
          : 'Retour Abonnement Goalify',
      isEn: isEn,
    );
  }

  Future<void> _openStoreSubscriptions() async {
    final isEn = AppStrings.isEnRead(context);
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    final url = isIOS
        ? 'https://apps.apple.com/account/subscriptions'
        : 'https://play.google.com/store/account/subscriptions';

    try {
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        AppToast.showInfo(
          context,
          isEn
              ? 'Open your store subscriptions at: $url'
              : 'Ouvrez vos abonnements dans le Store : $url',
        );
      }
    } catch (_) {
      if (mounted) {
        AppToast.showInfo(
          context,
          isEn
              ? 'Open your store subscriptions at: $url'
              : 'Ouvrez vos abonnements dans le Store : $url',
        );
      }
    }
  }

  String _reasonTitle(_CancelReason? reason, bool isEn) {
    switch (reason) {
      case _CancelReason.tooExpensive:
        return isEn ? 'Too expensive right now' : 'Trop cher pour le moment';
      case _CancelReason.noTime:
        return isEn
            ? 'Not enough time / taking a break'
            : 'Pas assez de temps / je fais une pause';
      case _CancelReason.goalsReached:
        return isEn
            ? 'I already reached my goals'
            : 'J\'ai déjà atteint mes objectifs';
      case _CancelReason.missingFeatures:
        return isEn
            ? 'Missing features or AI quality'
            : 'Il manque des fonctionnalités / qualité IA';
      case _CancelReason.technicalIssue:
        return isEn
            ? 'I encountered a bug'
            : 'Je rencontre un bug technique';
      case _CancelReason.other:
        return isEn ? 'Other reason' : 'Autre raison';
      case null:
        return isEn ? 'Not specified' : 'Non précisé';
    }
  }

  IconData _reasonIcon(_CancelReason reason) {
    switch (reason) {
      case _CancelReason.tooExpensive:
        return Icons.savings_outlined;
      case _CancelReason.noTime:
        return Icons.hourglass_bottom_rounded;
      case _CancelReason.goalsReached:
        return Icons.emoji_events_rounded;
      case _CancelReason.missingFeatures:
        return Icons.auto_awesome_outlined;
      case _CancelReason.technicalIssue:
        return Icons.bug_report_outlined;
      case _CancelReason.other:
        return Icons.chat_bubble_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = AppStrings.isEn(context);

    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.splashBackground,
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.splashBackground,
                  Color(0xFF1E1B4B),
                  AppColors.primary,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildTopBar(isEn),
                  _buildProgressBar(),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: SingleChildScrollView(
                        key: ValueKey<int>(_step),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                        child: _buildCurrentStep(goalProvider, isEn),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(bool isEn) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              if (_step > 0) {
                setState(() => _step--);
              } else if (context.canPop()) {
                context.pop();
              } else {
                context.go('/settings');
              }
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          Expanded(
            child: Text(
              isEn ? 'Manage Subscription' : 'Gérer mon abonnement',
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () => _keepSubscriptionAndExit(),
            child: Text(
              isEn ? 'Keep' : 'Garder',
              style: const TextStyle(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_step + 1) / 4.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          value: progress,
          minHeight: 5,
          backgroundColor: Colors.white.withOpacity(0.12),
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
        ),
      ),
    );
  }

  Widget _buildCurrentStep(GoalProvider goalProvider, bool isEn) {
    switch (_step) {
      case 0:
        return _buildStepLossRecap(goalProvider, isEn);
      case 1:
        return _buildStepSurvey(isEn);
      case 2:
        return _buildStepCounterOffer(goalProvider, isEn);
      default:
        return _buildStepFinalConfirmation(goalProvider, isEn);
    }
  }

  // ── ÉTAPE 1 : Rappel émotionnel de tout ce que l'utilisateur a construit ──
  Widget _buildStepLossRecap(GoalProvider goalProvider, bool isEn) {
    final user = goalProvider.user;
    final completedGoals =
        goalProvider.allGoals.where((g) => g.status == 'complete').length;
    final activeGoals =
        goalProvider.allGoals.where((g) => g.status == 'en_cours').length;

    final lostPerks = isEn
        ? [
            'Unlimited AI SMART goal crafting with the Master Strategist',
            'Monthly Streak Shield to protect your discipline',
            'Custom 30 to 90-day AI Quests & roadmaps',
            'Psychological DNA analysis PDF report',
            'Priority access to every new AI feature',
          ]
        : [
            'Reformulation SMART illimitée avec le Maître Stratège',
            '1 Bouclier de Série par mois pour sauver ta discipline',
            'Quêtes & roadmaps IA personnalisées (30 à 90 jours)',
            'Rapport PDF d\'analyse ADN psychologique',
            'Accès prioritaire à toutes les nouveautés IA',
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 8),
        // Mascotte sans rond ni bordure
        SizedBox(
          width: 120,
          height: 120,
          child: Image.asset(
            'Assets/Gardienne chibi à la clé magique.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.shield_rounded,
              color: AppColors.secondary,
              size: 56,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.16),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: AppColors.error.withOpacity(0.45)),
          ),
          child: Text(
            isEn ? 'BEFORE YOU GO' : 'AVANT DE PARTIR',
            style: AppTextStyles.labelSm.copyWith(
              color: const Color(0xFFFCA5A5),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          isEn
              ? 'Look at how far you\'ve come, ${user.name}'
              : 'Regarde tout le chemin parcouru, ${user.name}',
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineLgMobile.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isEn
              ? 'Most people quit right before discipline becomes a superpower. Cancelling removes your Premium momentum.'
              : 'La plupart abandonnent juste avant que la discipline devienne un réflexe. Résilier te prive de ton arsenal Premium.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMd.copyWith(
            color: const Color(0xFFCBD5E1),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),

        // Grille des vraies stats personnelles
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.85,
          children: [
            _StatLossCard(
              icon: Icons.local_fire_department_rounded,
              accent: const Color(0xFFF97316),
              value: isEn ? '${user.streakDays}d' : '${user.streakDays}j',
              label: isEn
                  ? 'Active streak (best ${user.bestStreakDays}d)'
                  : 'Série active (record ${user.bestStreakDays}j)',
            ),
            _StatLossCard(
              icon: Icons.bolt_rounded,
              accent: AppColors.secondary,
              value: '${user.xpPoints} XP',
              label: isEn ? 'Level ${user.level}' : 'Niveau ${user.level}',
            ),
            _StatLossCard(
              icon: Icons.flag_rounded,
              accent: AppColors.accentCyan,
              value: '$activeGoals',
              label: isEn ? 'Active goal(s)' : 'Objectif(s) en cours',
            ),
            _StatLossCard(
              icon: Icons.emoji_events_rounded,
              accent: AppColors.tertiary,
              value: '$completedGoals',
              label: isEn ? 'Completed goal(s)' : 'Objectif(s) réussi(s)',
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Carte des avantages perdus
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.lock_open_rounded,
                    color: Color(0xFFFCA5A5),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isEn
                        ? 'What you will lose access to:'
                        : 'Ce que tu vas perdre :',
                    style: AppTextStyles.title.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...lostPerks.map(
                (perk) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.remove_circle_outline_rounded,
                        color: Color(0xFFF87171),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          perk,
                          style: AppTextStyles.bodyMd.copyWith(
                            color: const Color(0xFFE2E8F0),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // CTA principal : Garder l'abonnement
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            onPressed: () => _keepSubscriptionAndExit(),
            icon: const Icon(Icons.shield_rounded, size: 20),
            label: Text(
              isEn
                  ? 'Keep my progress & Premium'
                  : 'Garder mes acquis & mon Premium',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => setState(() => _step = 1),
          child: Text(
            isEn ? 'Continue to cancellation' : 'Continuer vers la résiliation',
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF94A3B8),
            ),
          ),
        ),
      ],
    );
  }

  // ── ÉTAPE 2 : Enquête rapide pour comprendre le motif ─────────────────────
  Widget _buildStepSurvey(bool isEn) {
    final reasons = _CancelReason.values;
    final showTextBox = _selectedReason == _CancelReason.missingFeatures ||
        _selectedReason == _CancelReason.technicalIssue ||
        _selectedReason == _CancelReason.other;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          isEn
              ? 'Help us improve Goalify'
              : 'Aide-nous à rendre Goalify meilleur',
          style: AppTextStyles.headlineLgMobile.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isEn
              ? 'What is the main reason you want to leave? We may have a tailored solution for you.'
              : 'Quelle est la raison principale de ton départ ? On a peut-être une solution adaptée pour toi.',
          style: AppTextStyles.bodyMd.copyWith(
            color: const Color(0xFFCBD5E1),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        ...reasons.map((reason) {
          final isSelected = _selectedReason == reason;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _selectedReason = reason),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.secondary.withOpacity(0.16)
                      : Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.secondary
                        : Colors.white.withOpacity(0.12),
                    width: isSelected ? 1.6 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _reasonIcon(reason),
                      color: isSelected
                          ? AppColors.secondary
                          : const Color(0xFF94A3B8),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _reasonTitle(reason, isEn),
                        style: AppTextStyles.bodyMd.copyWith(
                          color: Colors.white,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? AppColors.secondary
                          : const Color(0xFF64748B),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        if (showTextBox) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _feedbackController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: isEn
                  ? 'Tell us more so we can fix it (optional)...'
                  : 'Dis-nous en plus pour qu\'on corrige ça (optionnel)...',
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              filled: true,
              fillColor: Colors.white.withOpacity(0.06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.secondary),
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.black,
              disabledBackgroundColor: Colors.white.withOpacity(0.12),
              disabledForegroundColor: Colors.white38,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _selectedReason == null
                ? null
                : () => setState(() => _step = 2),
            child: Text(
              isEn ? 'See tailored options' : 'Voir les solutions adaptées',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => _keepSubscriptionAndExit(),
            child: Text(
              isEn ? 'Never mind, keep my plan' : 'Finalement, je garde mon plan',
              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  // ── ÉTAPE 3 : Offre de rétention personnalisée selon le motif ─────────────
  Widget _buildStepCounterOffer(GoalProvider goalProvider, bool isEn) {
    final reason = _selectedReason ?? _CancelReason.other;

    late final IconData icon;
    late final Color accent;
    late final String badge;
    late final String title;
    late final String description;
    late final String primaryLabel;
    late final VoidCallback onPrimaryTap;

    switch (reason) {
      case _CancelReason.tooExpensive:
        icon = Icons.local_offer_rounded;
        accent = AppColors.secondary;
        badge = isEn ? 'SAVE 37%' : '-37% D\'ÉCONOMIE';
        title = isEn
            ? 'Pay €5.00/mo instead of €7.99/mo'
            : 'Passe à 5,00€/mois au lieu de 7,99€/mois';
        description = isEn
            ? 'Switching to the Annual Plan cuts your monthly cost by 37% — less than two coffees a month to keep your Master Mentor and Streak Shield all year.'
            : 'La formule Annuelle réduit ton coût mensuel de 37% (59,99€/an au lieu de 95,88€/an). Moins de deux cafés par mois pour garder ton Maître Stratège toute l\'année.';
        primaryLabel = isEn
            ? 'View Annual Offer (-37%)'
            : 'Voir l\'offre Annuelle (-37%)';
        onPrimaryTap = () => context.push('/paywall');
        break;

      case _CancelReason.noTime:
        icon = Icons.spa_rounded;
        accent = AppColors.tertiary;
        badge = isEn ? 'LOW-PRESSURE MODE' : 'RYTHME ALLÉGÉ';
        title = isEn
            ? 'Switch to 1 check-in every 2 days'
            : 'Passe à 1 rappel tous les 2 jours';
        description = isEn
            ? 'Busy weeks happen. Instead of losing your ${goalProvider.user.streakDays}-day streak and restarting from zero later, lighten your reminders right now and keep your Streak Shield ready.'
            : 'Les périodes chargées arrivent. Plutôt que de perdre ta série de ${goalProvider.user.streakDays}j et tout recommencer à zéro plus tard, allège tes rappels dès maintenant.';
        primaryLabel = isEn
            ? 'Activate light rhythm & stay'
            : 'Activer le rythme allégé & rester';
        onPrimaryTap = _activateLightRhythm;
        break;

      case _CancelReason.goalsReached:
        icon = Icons.rocket_launch_rounded;
        accent = AppColors.accentPurple;
        badge = isEn ? 'NEXT LEVEL' : 'NIVEAU SUPÉRIEUR';
        title = isEn
            ? 'Champions don\'t stop at the summit'
            : 'Un maître ne s\'arrête pas au sommet';
        description = isEn
            ? 'Congrats on your victories! Turn that winning momentum into your next bold 30-day SMART quest with your AI mentor right now.'
            : 'Bravo pour tes victoires ! Transforme cet élan en une nouvelle quête SMART de 30 jours avec ton mentor IA dès aujourd\'hui.';
        primaryLabel = isEn
            ? 'Forge my next SMART goal'
            : 'Forger mon prochain objectif';
        onPrimaryTap = () => context.push('/create-goal');
        break;

      case _CancelReason.missingFeatures:
      case _CancelReason.technicalIssue:
      case _CancelReason.other:
        icon = Icons.support_agent_rounded;
        accent = AppColors.accentCyan;
        badge = isEn ? 'DIRECT LINE' : 'LIGNE DIRECTE';
        title = isEn
            ? 'Tell the founder directly'
            : 'Parle directement au créateur';
        description = isEn
            ? 'Goalify evolves every week thanks to members like you. Share your exact pain point and we\'ll prioritize fixing or building it.'
            : 'Goalify évolue chaque semaine grâce aux retours de sa communauté. Envoie-nous ton retour pour qu\'on corrige ou construise ce qui te manque.';
        primaryLabel = isEn
            ? 'Send my feedback by email'
            : 'Envoyer mon retour par e-mail';
        onPrimaryTap = _sendReasonFeedback;
        break;
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent.withOpacity(0.16),
            border: Border.all(color: accent.withOpacity(0.5), width: 2),
          ),
          child: Icon(icon, color: accent, size: 40),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.18),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: accent.withOpacity(0.45)),
          ),
          child: Text(
            badge,
            style: AppTextStyles.labelSm.copyWith(
              color: accent,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineLgMobile.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(
              color: const Color(0xFFE2E8F0),
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor:
                  accent == AppColors.secondary ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            onPressed: _isApplyingAction ? null : onPrimaryTap,
            child: _isApplyingAction
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    primaryLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (reason == _CancelReason.missingFeatures ||
            reason == _CancelReason.technicalIssue ||
            reason == _CancelReason.other)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.secondary,
                side: const BorderSide(color: AppColors.secondary),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => _keepSubscriptionAndExit(),
              child: Text(
                isEn ? 'Keep my subscription' : 'Conserver mon abonnement',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        TextButton(
          onPressed: () => setState(() => _step = 3),
          child: Text(
            isEn ? 'No thanks, continue' : 'Non merci, continuer',
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF94A3B8),
            ),
          ),
        ),
      ],
    );
  }

  // ── ÉTAPE 4 : Confirmation finale honnête (redirection vers le Store) ─────
  Widget _buildStepFinalConfirmation(GoalProvider goalProvider, bool isEn) {
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    final storeName = isIOS ? 'App Store' : 'Google Play';

    return Column(
      children: [
        const SizedBox(height: 18),
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.error.withOpacity(0.14),
            border: Border.all(
              color: AppColors.error.withOpacity(0.4),
              width: 2,
            ),
          ),
          child: const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFF87171),
            size: 40,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          isEn ? 'Final step' : 'Dernière étape',
          style: AppTextStyles.headlineLgMobile.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          isEn
              ? 'Subscriptions are billed and managed directly by $storeName. Tapping below will open your $storeName subscriptions page so you can cancel anytime.'
              : 'Les abonnements sont gérés et facturés directement par $storeName. Le bouton ci-dessous ouvre la page de gestion de tes abonnements $storeName pour finaliser la résiliation.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMd.copyWith(
            color: const Color(0xFFCBD5E1),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.tertiary,
                text: isEn
                    ? 'Your access stays active until the end of your current billing period.'
                    : 'Ton accès reste actif jusqu\'à la fin de ta période déjà payée.',
              ),
              const SizedBox(height: 10),
              _InfoRow(
                icon: Icons.storage_rounded,
                color: AppColors.accentCyan,
                text: isEn
                    ? 'Your goals and XP history stay saved in your account.'
                    : 'Tes objectifs et ton historique XP restent sauvegardés.',
              ),
              const SizedBox(height: 10),
              _InfoRow(
                icon: Icons.restart_alt_rounded,
                color: AppColors.secondary,
                text: isEn
                    ? 'You can come back anytime — your Master Mentor awaits.'
                    : 'Tu peux revenir quand tu veux — ton Maître Stratège t\'attendra.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            onPressed: () => _keepSubscriptionAndExit(),
            icon: const Icon(Icons.favorite_rounded, size: 19),
            label: Text(
              isEn
                  ? 'Actually, stay with my Mentor!'
                  : 'Finalement, je reste avec mon Mentor !',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFFCA5A5),
              side: BorderSide(color: AppColors.error.withOpacity(0.55)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _openStoreSubscriptions,
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text(
              isEn
                  ? 'Manage / cancel on $storeName'
                  : 'Gérer / résilier sur $storeName',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatLossCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String value;
  final String label;

  const _StatLossCard({
    required this.icon,
    required this.accent,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.11)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title.copyWith(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm.copyWith(
                    color: const Color(0xFF94A3B8),
                    fontSize: 10.5,
                    height: 1.2,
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _InfoRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySm.copyWith(
              color: const Color(0xFFE2E8F0),
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
