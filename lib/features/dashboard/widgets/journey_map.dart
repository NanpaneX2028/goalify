import 'package:flutter/material.dart';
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
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            'PARCOURS DE L\'OBJECTIF',
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
              letterSpacing: 2.0,
            ),
          ),
        ),
        ...steps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          final isLast = index == steps.length - 1;

          return _JourneyStepRow(
            step: step,
            isLast: isLast,
            onTap: () => onStepTap?.call(step.id),
          );
        }),
      ],
    );
  }
}

class _JourneyStepRow extends StatelessWidget {
  final JourneyStep step;
  final bool isLast;
  final VoidCallback? onTap;

  const _JourneyStepRow({
    required this.step,
    required this.isLast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 130,
            child: step.isLeft
                ? Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _StepLabel(step: step, onTap: onTap),
                    ),
                  )
                : null,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Container(
                  width: 2,
                  color: _lineColor(step.status),
                ),
              ),
              GestureDetector(
                onTap: onTap,
                child: _StepNode(status: step.status),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: _nextLineColor(step.status),
                  ),
                )
              else
                const SizedBox(height: 24),
            ],
          ),
          Expanded(
            child: !step.isLeft
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: _StepLabel(step: step, onTap: onTap),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  Color _lineColor(JourneyStepStatus status) {
    return switch (status) {
      JourneyStepStatus.completed => AppColors.primary,
      JourneyStepStatus.current   => AppColors.primary,
      _                           => AppColors.outlineVariant,
    };
  }

  Color _nextLineColor(JourneyStepStatus status) {
    return switch (status) {
      JourneyStepStatus.completed => AppColors.primary,
      _                           => AppColors.outlineVariant,
    };
  }
}

class _StepNode extends StatelessWidget {
  final JourneyStepStatus status;

  const _StepNode({required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      JourneyStepStatus.completed => Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 24),
        ),
      JourneyStepStatus.current => Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.play_arrow, color: Colors.white, size: 26),
        ),
      JourneyStepStatus.locked => Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
          ),
          child: Icon(Icons.lock_outline, color: AppColors.onSurfaceVariant, size: 22),
        ),
      JourneyStepStatus.reward => Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.military_tech, color: Colors.white, size: 24),
        ),
      JourneyStepStatus.final_goal => Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Icon(Icons.flag_outlined, color: AppColors.onSurfaceVariant, size: 22),
        ),
    };
  }
}

class _StepLabel extends StatelessWidget {
  final JourneyStep step;
  final VoidCallback? onTap;

  const _StepLabel({required this.step, this.onTap});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color labelColor, Color titleColor) = switch (step.status) {
      JourneyStepStatus.completed  => (const Color(0xFFDCFCE7), const Color(0xFF166534), AppColors.onBackground),
      JourneyStepStatus.current    => (AppColors.surface, AppColors.primary, AppColors.onBackground),
      JourneyStepStatus.locked     => (AppColors.surfaceContainerLow, AppColors.onSurfaceVariant, AppColors.onSurfaceVariant),
      JourneyStepStatus.reward     => (const Color(0xFFFEF3C7), const Color(0xFFB45309), AppColors.onBackground),
      JourneyStepStatus.final_goal => (AppColors.surfaceContainerLow, AppColors.onSurfaceVariant, AppColors.onSurfaceVariant),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (step.label != null)
              Text(
                step.label!,
                style: AppTextStyles.labelSm.copyWith(
                  color: labelColor,
                  fontSize: 9,
                  letterSpacing: 0.8,
                ),
              ),
            Text(
              step.title,
              style: AppTextStyles.bodySm.copyWith(
                color: titleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
