import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../../new_goal/services/ai_service.dart';
import '../models/dashboard_models.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/journey_map.dart';
import '../widgets/main_goal_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        return Scaffold(
          backgroundColor: context.bgColor,
          appBar: DashboardAppBar(user: goalProvider.user),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              const SizedBox(height: 4),

              // Carte Objectif Principal
              MainGoalCard(goal: goalProvider.mainGoal),

              const SizedBox(height: 8),

              // Journey Map dynamique avec explications des étapes
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: JourneyMap(
                  steps: goalProvider.journeySteps,
                  onStepTap: (stepId) {
                    final step = goalProvider.journeySteps.firstWhere((s) => s.id == stepId);
                    _showStepDetailsModal(context, goalProvider, step);
                  },
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  void _showStepDetailsModal(BuildContext context, GoalProvider goalProvider, JourneyStep step) {
    final aiService = AiService();
    String? mentorTip;
    bool isLoadingTip = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateModal) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'Assets/Cible brillante avec fléchette dorée.png',
                    width: 30,
                    height: 30,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      step.title,
                      style: AppTextStyles.title.copyWith(color: context.textColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                step.description.isNotEmpty
                    ? step.description
                    : AppStrings.defaultStepDescription(context),
                style: AppTextStyles.bodyMd.copyWith(color: context.subtitleColor, height: 1.4),
              ),
              const SizedBox(height: 16),

              // Bouton Astuce Mentor
              if (mentorTip == null && !isLoadingTip)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(color: AppColors.secondary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    minimumSize: const Size(double.infinity, 42),
                  ),
                  onPressed: () async {
                    setStateModal(() => isLoadingTip = true);
                    final lang = context.read<LocaleProvider>().activeLanguageCode;
                    final tip = await aiService.getMilestoneTip(
                      goalProvider.mainGoal.title,
                      step.title,
                      step.description,
                      language: lang,
                    );
                    setStateModal(() {
                      mentorTip = tip;
                      isLoadingTip = false;
                    });
                    NotificationService.showMentorAdviceNotification(
                      advice: tip,
                      goalTitle: goalProvider.mainGoal.title,
                    );
                  },
                  icon: const Icon(Icons.lightbulb_rounded, size: 18),
                  label: Text(AppStrings.askMentorTip(context), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),

              if (isLoadingTip)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.secondary),
                    ),
                  ),
                ),

              if (mentorTip != null)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.isDarkMode ? const Color(0xFF451A03) : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.auto_awesome, color: AppColors.secondary, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            AppStrings.mentorAdvice(context),
                            style: AppTextStyles.labelSm.copyWith(color: context.isDarkMode ? AppColors.secondary : const Color(0xFFB45309), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        mentorTip!,
                        style: AppTextStyles.bodySm.copyWith(color: context.textColor, fontStyle: FontStyle.italic, height: 1.3),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              if (step.status == JourneyStepStatus.locked)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.containerLowColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Image.asset('Assets/Gardienne chibi à la clé magique.png', width: 40, height: 40, fit: BoxFit.contain),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.stepLockedMessage(context),
                          style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor),
                        ),
                      ),
                    ],
                  ),
                )
              else if (step.status != JourneyStepStatus.completed)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      goalProvider.completeStep(step.id);
                      AppToast.showXp(context, AppStrings.stepCompletedToast(context));
                    },
                    child: Text(AppStrings.validateStepBtn(context), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('Assets/Validation d\'étape.png', width: 36, height: 36, fit: BoxFit.contain),
                      const SizedBox(width: 8),
                      Text(
                        AppStrings.stepCompletedLabel(context),
                        style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    final destinations = [
      (icon: Icons.dashboard_rounded, label: AppStrings.home(context)),
      (icon: Icons.emoji_events_rounded, label: AppStrings.league(context)),
      (icon: Icons.flag_rounded, label: AppStrings.goals(context)),
      (icon: Icons.account_circle_rounded, label: AppStrings.profile(context)),
      (icon: Icons.tune_rounded, label: AppStrings.settings(context)),
    ];

    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 4),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(context.isDarkMode ? 0.3 : 0.08),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: NavigationBar(
          backgroundColor: context.cardColor,
          elevation: 0,
          height: 64,
          selectedIndex: _selectedNavIndex,
          indicatorColor: context.isDarkMode ? AppColors.accentPurple.withOpacity(0.3) : AppColors.primary.withOpacity(0.12),
          onDestinationSelected: (index) {
            if (index == 1) {
              _showComingSoonDialog();
            } else if (index == 2) {
              context.push('/goals');
            } else if (index == 3) {
              context.push('/profile');
            } else if (index == 4) {
              context.push('/settings');
            } else {
              setState(() => _selectedNavIndex = index);
            }
          },
          destinations: destinations.map((dest) {
            return NavigationDestination(
              icon: Icon(dest.icon, color: context.subtitleColor),
              selectedIcon: Icon(dest.icon, color: context.isDarkMode ? AppColors.secondary : AppColors.primary),
              label: dest.label,
            );
          }).toList(),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
      ),
    );
  }

  void _showComingSoonDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ctx.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text('🏆', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            Text(
              AppStrings.leaguesTitle(ctx),
              style: AppTextStyles.title.copyWith(color: ctx.textColor, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.leaguesSubtitle(ctx),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(color: ctx.subtitleColor),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ctx.isDarkMode ? AppColors.accentPurple : AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppStrings.gotIt(ctx)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
