import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../dashboard/models/dashboard_models.dart';

class GoalDetailScreen extends StatelessWidget {
  final String goalId;

  const GoalDetailScreen({super.key, required this.goalId});

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        // Recherche de l'objectif correspondant ou de l'objectif principal
        final goal = goalProvider.allGoals.firstWhere(
          (g) => g.id == goalId,
          orElse: () => goalProvider.mainGoal,
        );

        final user = goalProvider.user;
        final steps = goalProvider.journeySteps;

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
              onPressed: () => context.pop(),
            ),
            title: Column(
              children: [
                Text(
                  'PERFORMANCE TRACKER',
                  style: AppTextStyles.labelSm.copyWith(
                    color: context.subtitleColor,
                    fontSize: 9,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Détails de l\'Objectif',
                  style: AppTextStyles.title.copyWith(color: context.textColor, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(Icons.share_outlined, color: context.textColor, size: 20),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lien de partage généré ! 🚀')),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── 1. Carte Insight Quotidien ─────────────────────────────
              _buildInsightCard(context),

              const SizedBox(height: 16),

              // ── 2. Carte Héro Objectif & Progression ──────────────────
              _buildHeroGoalCard(context, goal, user),

              const SizedBox(height: 24),

              // ── 3. Section Méthode S.M.A.R.T. ─────────────────────────
              _buildSmartMethodSection(context, goal),

              const SizedBox(height: 24),

              // ── 4. Section Historique Récent des Étapes ───────────────
              _buildStepsHistorySection(context, steps, goalProvider),

              const SizedBox(height: 32),
            ],
          ),

          // ── 5. Bouton Sticky Check-in du Jour ──────────────────────────
          bottomNavigationBar: _buildStickyCheckInButton(context, goalProvider, steps),
        );
      },
    );
  }

  // ── 1. Carte Insight Quotidien ───────────────────────────────────────
  Widget _buildInsightCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.isDarkMode ? const Color(0xFF312E81) : AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.show_chart_rounded, color: AppColors.secondary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'INSIGHT QUOTIDIEN',
                    style: AppTextStyles.labelSm.copyWith(
                      color: const Color(0xFFB45309),
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Vous figurez dans le top 5% des pratiquants cette semaine. Maintenez cette rigueur.',
                  style: AppTextStyles.bodySm.copyWith(
                    color: context.textColor,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. Carte Héro & Progression Globale ──────────────────────────────
  Widget _buildHeroGoalCard(BuildContext context, MainGoal goal, UserProfile user) {
    final percent = (goal.progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image / Background Header with Badges
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  bottom: -10,
                  child: Image.asset(
                    'Assets/Cible brillante avec fléchette dorée.png',
                    width: 110,
                    height: 110,
                    fit: BoxFit.contain,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                CircleAvatar(radius: 3, backgroundColor: Colors.white),
                                SizedBox(width: 4),
                                Text(
                                  'EN COURS • FOCUS',
                                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Row(
                              children: [
                                Image.asset(
                                  user.streakDays > 0
                                      ? 'Assets/Icône de flamme ardente en 3D.png'
                                      : 'Assets/Icône de flamme argentée en 3D.png',
                                  width: 14,
                                  height: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${user.streakDays}j consécutifs',
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Goal Title & Subtitle
          Text(
            goal.title,
            style: AppTextStyles.headlineSm.copyWith(
              color: context.textColor,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            goal.subtitle.isNotEmpty ? goal.subtitle : 'Discipline quotidienne & suivi SMART',
            style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor, fontSize: 13),
          ),

          const SizedBox(height: 20),

          // Progression Bar Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PROGRESSION GLOBALE',
                style: AppTextStyles.labelSm.copyWith(
                  color: context.subtitleColor,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$percent %',
                style: AppTextStyles.headlineSm.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: goal.progress.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: context.containerLowColor,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
            ),
          ),

          const SizedBox(height: 12),

          // Sub Details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag_outlined, color: AppColors.secondary, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${goal.stepsCompleted} / ${goal.stepsTotal} étapes validées',
                    style: AppTextStyles.bodySm.copyWith(color: context.textColor, fontWeight: FontWeight.bold, fontSize: 11.5),
                  ),
                ],
              ),
              Text(
                'Récompense : +${goal.xpReward} XP',
                style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 3. Section Méthode S.M.A.R.T. ────────────────────────────────────
  Widget _buildSmartMethodSection(BuildContext context, MainGoal goal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MÉTHODE S.M.A.R.T.',
                  style: AppTextStyles.labelSm.copyWith(
                    color: context.textColor,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Alignement opérationnel et indicateurs clés',
                  style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor, fontSize: 11),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '4 / 4 validés',
                style: TextStyle(color: Color(0xFF166534), fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Grille 2x2 des 4 piliers SMART
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          children: [
            _SmartTile(
              label: 'SPÉCIFIQUE',
              title: 'Cadrage Précis',
              sub: 'Objectif taillé pour l\'action',
              icon: Icons.track_changes_rounded,
              color: AppColors.primary,
            ),
            _SmartTile(
              label: 'MESURABLE',
              title: 'Métrique XP & Steps',
              sub: '${goal.stepsTotal} jalons à accomplir',
              icon: Icons.analytics_outlined,
              color: AppColors.secondary,
            ),
            _SmartTile(
              label: 'ATTEIGNABLE',
              title: 'Niveau Calibré',
              sub: 'Roadmap progressive',
              icon: Icons.verified_user_outlined,
              color: const Color(0xFF10B981),
            ),
            _SmartTile(
              label: 'TEMPOREL',
              title: 'Deadline Fixée',
              sub: '30 jours de discipline',
              icon: Icons.calendar_today_rounded,
              color: AppColors.accentPurple,
            ),
          ],
        ),
      ],
    );
  }

  // ── 4. Section Historique Récent des Étapes ───────────────────────────
  Widget _buildStepsHistorySection(BuildContext context, List<JourneyStep> steps, GoalProvider provider) {
    final completedList = steps.where((s) => s.status == JourneyStepStatus.completed).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HISTORIQUE RÉCENT',
                  style: AppTextStyles.labelSm.copyWith(
                    color: context.textColor,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${completedList.length} étape${completedList.length > 1 ? 's' : ''} validée${completedList.length > 1 ? 's' : ''} sur le parcours',
                  style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor, fontSize: 11),
                ),
              ],
            ),
            Text(
              'Voir Tout >',
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (completedList.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.secondary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Aucune étape validée pour l\'instant. Commencez votre première session !',
                    style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor),
                  ),
                ),
              ],
            ),
          )
        else
          ...completedList.take(3).map((step) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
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
              child: Row(
                children: [
                  Image.asset(
                    'Assets/Badge de validation verte brillante (1).png',
                    width: 28,
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: AppTextStyles.title.copyWith(
                            color: context.textColor,
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          step.description.isNotEmpty ? step.description : 'Étape validée avec succès',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '+30 XP',
                      style: TextStyle(color: Color(0xFFB45309), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  // ── 5. Bouton Sticky Check-in ─────────────────────────────────────────
  Widget _buildStickyCheckInButton(BuildContext context, GoalProvider provider, List<JourneyStep> steps) {
    final currentStep = steps.firstWhere(
      (s) => s.status == JourneyStepStatus.current,
      orElse: () => steps.first,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(top: BorderSide(color: context.borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        height: 52,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          onPressed: () {
            if (currentStep.status == JourneyStepStatus.current) {
              provider.completeStep(currentStep.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Session du jour validée ! +30 XP ⭐ & Streak mis à jour 🔥'),
                  backgroundColor: Color(0xFF166534),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Toutes les étapes actuelles sont déjà complétées ! 🎉')),
              );
            }
          },
          icon: Image.asset('Assets/Cible brillante avec fléchette dorée.png', width: 22, height: 22),
          label: const Text(
            'ENREGISTRER LE CHECK-IN DU JOUR (+30 XP)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ),
    );
  }
}

class _SmartTile extends StatelessWidget {
  final String label;
  final String title;
  final String sub;
  final IconData icon;
  final Color color;

  const _SmartTile({
    required this.label,
    required this.title,
    required this.sub,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSm.copyWith(
                  color: context.subtitleColor,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(icon, color: color, size: 16),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title.copyWith(
              color: context.textColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
