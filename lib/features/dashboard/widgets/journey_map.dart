import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/dashboard_models.dart';

class JourneyMap extends StatelessWidget {
  final List<JourneyStep> steps;
  final ValueChanged<String>? onStepTap;

  const JourneyMap({
    super.key,
    required this.steps,
    this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // En-tête de la Roadmap
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.route_rounded, color: context.isDarkMode ? AppColors.secondary : AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  AppStrings.ambitionPath(context),
                  style: AppTextStyles.labelSm.copyWith(
                    color: context.isDarkMode ? AppColors.secondary : AppColors.primary,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Liste Élongée des Étapes (Aérée & Spacieuse)
        ...steps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          final isLast = index == steps.length - 1;

          return _LongJourneyStepRow(
            step: step,
            stepIndex: index + 1,
            isLast: isLast,
            onTap: () => onStepTap?.call(step.id),
          );
        }),

        const SizedBox(height: 20),
      ],
    );
  }
}

class _LongJourneyStepRow extends StatelessWidget {
  final JourneyStep step;
  final int stepIndex;
  final bool isLast;
  final VoidCallback? onTap;

  const _LongJourneyStepRow({
    required this.step,
    required this.stepIndex,
    required this.isLast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const double connectorLineHeight = 55.0;

    return Column(
      children: [
        // 1. Ligne Connectrice Supérieure
        Center(
          child: Container(
            width: 4,
            height: connectorLineHeight,
            decoration: BoxDecoration(
              color: _lineColor(step.status, context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),

        // 2. Ligne Centrale avec Nœud & Carte d'Étape
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: step.isLeft
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: _StepCardLabel(step: step, stepIndex: stepIndex, onTap: onTap),
                      ),
                    )
                  : const SizedBox(),
            ),

            GestureDetector(
              onTap: onTap,
              child: _GamifiedNode(status: step.status),
            ),

            Expanded(
              child: !step.isLeft
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: _StepCardLabel(step: step, stepIndex: stepIndex, onTap: onTap),
                      ),
                    )
                  : const SizedBox(),
            ),
          ],
        ),

        // 3. Ligne Connectrice Inférieure
        if (!isLast)
          Center(
            child: Container(
              width: 4,
              height: connectorLineHeight,
              decoration: BoxDecoration(
                color: _nextLineColor(step.status, context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          )
        else
          const SizedBox(height: 32),
      ],
    );
  }

  Color _lineColor(JourneyStepStatus status, BuildContext context) {
    return switch (status) {
      JourneyStepStatus.completed => AppColors.tertiary,
      JourneyStepStatus.current   => context.isDarkMode ? AppColors.secondary : AppColors.primary,
      _                           => context.borderColor,
    };
  }

  Color _nextLineColor(JourneyStepStatus status, BuildContext context) {
    return switch (status) {
      JourneyStepStatus.completed => AppColors.tertiary,
      _                           => context.borderColor,
    };
  }
}

class _GamifiedNode extends StatelessWidget {
  final JourneyStepStatus status;

  const _GamifiedNode({required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      JourneyStepStatus.completed => Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.tertiary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.tertiary.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 32),
        ),
      JourneyStepStatus.current => Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            color: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.secondary, width: 3.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentPurple.withOpacity(0.45),
                blurRadius: 18,
                spreadRadius: 3,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
        ),
      JourneyStepStatus.locked => Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: context.cardColor,
            shape: BoxShape.circle,
            border: Border.all(color: context.borderColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(Icons.lock_rounded, color: context.subtitleColor.withOpacity(0.6), size: 24),
        ),
      JourneyStepStatus.reward => Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(child: Text('🎁', style: TextStyle(fontSize: 28))),
        ),
      JourneyStepStatus.final_goal => Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.accentPurple,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.accentPurple.withOpacity(0.4),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(child: Text('🏁', style: TextStyle(fontSize: 30))),
        ),
    };
  }
}

class _StepCardLabel extends StatelessWidget {
  final JourneyStep step;
  final int stepIndex;
  final VoidCallback? onTap;

  const _StepCardLabel({
    required this.step,
    required this.stepIndex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color labelColor, Color titleColor) = switch (step.status) {
      JourneyStepStatus.completed  => (context.isDarkMode ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7), context.isDarkMode ? const Color(0xFF34D399) : const Color(0xFF166534), context.textColor),
      JourneyStepStatus.current    => (context.cardColor, context.isDarkMode ? AppColors.secondary : AppColors.primary, context.textColor),
      JourneyStepStatus.locked     => (context.cardColor, context.subtitleColor, context.subtitleColor),
      JourneyStepStatus.reward     => (context.isDarkMode ? const Color(0xFF78350F) : const Color(0xFFFEF3C7), const Color(0xFFF59E0B), context.textColor),
      JourneyStepStatus.final_goal => (context.isDarkMode ? const Color(0xFF581C87) : const Color(0xFFF3E8FF), const Color(0xFFA855F7), context.textColor),
    };

    final isCurrent = step.status == JourneyStepStatus.current;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent ? AppColors.secondary : context.borderColor,
            width: isCurrent ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: labelColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    AppStrings.stepNumber(context, stepIndex),
                    style: AppTextStyles.labelSm.copyWith(
                      color: labelColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              step.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySm.copyWith(
                color: titleColor,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
