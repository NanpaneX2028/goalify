import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../dashboard/models/dashboard_models.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  int _selectedFilterIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        final allGoals = goalProvider.allGoals;
        final filteredGoals = allGoals.where((goal) {
          if (_selectedFilterIndex == 1) return goal.status == 'en_cours';
          if (_selectedFilterIndex == 2) return goal.status == 'complete';
          return true;
        }).toList();

        return Scaffold(
          backgroundColor: context.bgColor,
          appBar: AppBar(
            backgroundColor: context.cardColor,
            elevation: 0,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: context.borderColor),
            ),
            title: Text(
              'Mes Objectifs',
              style: AppTextStyles.title.copyWith(color: context.textColor),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(Icons.add_circle_outline_rounded, color: context.textColor, size: 24),
                onPressed: () => context.push('/create-goal'),
              ),
            ],
          ),
          body: Column(
            children: [
              _buildFilterBar(context, allGoals.length),
              Expanded(
                child: filteredGoals.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredGoals.length,
                        itemBuilder: (context, index) {
                          final goal = filteredGoals[index];
                          final isMain = goalProvider.mainGoal.id == goal.id;

                          return _GoalCardItem(
                            goal: goal,
                            isMain: isMain,
                            onSetActive: () {
                              goalProvider.setActiveGoal(goal);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Déclaré comme Objectif Principal ! 🎯'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                            onToggleComplete: () async {
                              final wasComplete = goal.status == 'complete';
                              await goalProvider.toggleGoalCompletion(goal.id);
                              if (!wasComplete && context.mounted) {
                                _showCelebrationDialog(context, goal);
                              }
                            },
                            onDelete: () {
                              _showDeleteDialog(context, goalProvider, goal.id);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            onPressed: () => context.push('/create-goal'),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text('Nouvel Objectif SMART', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  Widget _buildFilterBar(BuildContext context, int totalCount) {
    final filters = ['Tous ($totalCount)', 'En cours', 'Complétés'];

    return Container(
      color: context.cardColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: filters.asMap().entries.map((entry) {
          final index = entry.key;
          final label = entry.value;
          final isSelected = _selectedFilterIndex == index;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedFilterIndex = index),
              selectedColor: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : context.subtitleColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
              backgroundColor: context.containerLowColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              side: BorderSide.none,
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.flag_rounded, size: 64, color: AppColors.outlineVariant),
            const SizedBox(height: 16),
            Text(
              'Aucun objectif trouvé',
              style: AppTextStyles.title.copyWith(color: context.textColor),
            ),
            const SizedBox(height: 8),
            Text(
              'Créez un nouvel objectif en discutant avec votre mentor IA SMART !',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(color: context.subtitleColor),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => context.push('/create-goal'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Créer un objectif'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCelebrationDialog(BuildContext context, MainGoal goal) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: context.cardColor,
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'Assets/Badge de validation verte brillante (1).png',
                width: 64,
                height: 64,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 12),
              Text(
                'Objectif Accompli !',
                style: AppTextStyles.headlineSm.copyWith(
                  color: context.textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: context.isDarkMode ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.secondary),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.secondary, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '+${goal.xpReward} XP Gagnés !',
                      style: TextStyle(
                        color: context.isDarkMode ? AppColors.secondary : const Color(0xFFB45309),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Text('🗡️', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '« Glorieux accomplissement, élève ! La discipline est le pont entre tes aspirations et tes victoires. Continue de forger ton destin. »',
                        style: AppTextStyles.bodySm.copyWith(
                          color: context.textColor,
                          fontStyle: FontStyle.italic,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Glory & Continuer !', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, GoalProvider provider, String goalId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: context.cardColor,
        title: Text('Supprimer l\'objectif ?', style: TextStyle(color: context.textColor)),
        content: Text('Voulez-vous vraiment supprimer cet objectif ? Cette action est irréversible.', style: TextStyle(color: context.subtitleColor)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              provider.deleteGoal(goalId);
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _GoalCardItem extends StatelessWidget {
  final MainGoal goal;
  final bool isMain;
  final VoidCallback onSetActive;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;

  const _GoalCardItem({
    required this.goal,
    required this.isMain,
    required this.onSetActive,
    required this.onToggleComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = goal.status == 'complete';

    return GestureDetector(
      onTap: () => context.push('/goal-detail/${goal.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isMain ? AppColors.secondary : context.borderColor,
          width: isMain ? 2 : 1,
        ),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? (context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7))
                      : context.containerLowColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isCompleted
                      ? Image.asset(
                          'Assets/Badge de validation verte brillante (1).png',
                          width: 32,
                          height: 32,
                          fit: BoxFit.contain,
                        )
                      : Image.asset(
                          'Assets/Cible brillante avec fléchette dorée.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (isMain)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '★ PRINCIPAL',
                              style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? (context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7))
                                : context.containerLowColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isCompleted ? 'Complété' : 'En cours',
                            style: TextStyle(
                              color: isCompleted ? AppColors.tertiary : context.textColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: context.isDarkMode ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '+${goal.xpReward} XP',
                            style: TextStyle(
                              color: context.isDarkMode ? AppColors.secondary : const Color(0xFFB45309),
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      goal.title,
                      style: AppTextStyles.title.copyWith(
                        color: context.textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      goal.subtitle,
                      style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                iconColor: context.textColor,
                color: context.cardColor,
                onSelected: (val) {
                  if (val == 'main') onSetActive();
                  if (val == 'toggle') onToggleComplete();
                  if (val == 'delete') onDelete();
                },
                itemBuilder: (ctx) => [
                  if (!isMain && !isCompleted)
                    PopupMenuItem(
                      value: 'main',
                      child: Row(
                        children: [
                          Icon(Icons.star_outline_rounded, size: 18, color: context.textColor),
                          const SizedBox(width: 8),
                          Text('Définir comme principal', style: TextStyle(color: context.textColor)),
                        ],
                      ),
                    ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Row(
                      children: [
                        Icon(
                          isCompleted ? Icons.refresh_rounded : Icons.check_circle_outline_rounded,
                          size: 18,
                          color: context.textColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isCompleted ? 'Marquer en cours' : 'Marquer comme terminé (+${goal.xpReward} XP)',
                          style: TextStyle(color: context.textColor),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                        SizedBox(width: 8),
                        Text('Supprimer', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progression',
                style: AppTextStyles.bodySm.copyWith(color: context.textColor),
              ),
              Text(
                '${(goal.progress * 100).round()}%',
                style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.bold, color: AppColors.secondary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: goal.progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: context.containerLowColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                isCompleted ? AppColors.tertiary : AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (!isMain && !isCompleted)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: BorderSide(color: context.borderColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: onSetActive,
                  child: Text('Activer sur le Dashboard', style: TextStyle(fontSize: 11, color: context.textColor)),
                ),
              const Spacer(),
              TextButton.icon(
                onPressed: onToggleComplete,
                icon: Icon(
                  isCompleted ? Icons.refresh_rounded : Icons.check_rounded,
                  size: 16,
                  color: isCompleted ? context.subtitleColor : AppColors.tertiary,
                ),
                label: Text(
                  isCompleted ? 'Rouvrir' : 'Terminer',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? context.subtitleColor : AppColors.tertiary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }
}
