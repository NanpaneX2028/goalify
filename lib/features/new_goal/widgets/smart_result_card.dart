import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/chat_message.dart';

class SmartResultCard extends StatelessWidget {
  final SmartGoalResult result;
  final VoidCallback onValidate;
  final VoidCallback onRetry;

  const SmartResultCard({
    super.key,
    required this.result,
    required this.onValidate,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.isDarkMode ? AppColors.accentPurple : AppColors.primary.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── En-tête : Badge SMART + Mascotte ─────────
          Row(
            children: [
              Image.asset(
                'Assets/GenerationSMART.png',
                width: 44,
                height: 44,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  AppStrings.smartGoalBadge(context),
                  style: AppTextStyles.labelSm.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.verified, color: Color(0xFF22C55E), size: 20),
            ],
          ),

          const SizedBox(height: 12),

          // ── Objectif reformulé (le texte principal) ───
          Text(
            result.reformulated,
            style: AppTextStyles.title.copyWith(
              color: context.textColor,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 16),

          // ── Grille des 5 critères S.M.A.R.T. ──────────
          _SmartCriterionRow(
            letter: 'S',
            label: AppStrings.smartCritSpecific(context),
            value: result.specific,
          ),
          _SmartCriterionRow(
            letter: 'M',
            label: AppStrings.smartCritMeasurable(context),
            value: result.measurable,
          ),
          _SmartCriterionRow(
            letter: 'A',
            label: AppStrings.smartCritAchievable(context),
            value: result.achievable,
          ),
          _SmartCriterionRow(
            letter: 'R',
            label: AppStrings.smartCritRelevant(context),
            value: result.relevant,
          ),
          _SmartCriterionRow(
            letter: 'T',
            label: AppStrings.smartCritTimeBound(context),
            value: result.timeBound,
          ),

          const SizedBox(height: 12),

          // ── Conseil motivant du mentor ─────────────────
          if (result.tip.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.isDarkMode ? const Color(0xFF451A03) : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.secondary.withOpacity(0.4),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome,
                      color: AppColors.secondary, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result.tip,
                      style: AppTextStyles.bodySm.copyWith(
                        color: context.textColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // ── Boutons d'action ──────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onRetry,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: context.borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(AppStrings.adjustAction(context), style: TextStyle(color: context.textColor)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onValidate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    AppStrings.letsGoAction(context),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Widget d'un critère SMART ─────────────────────────────
class _SmartCriterionRow extends StatelessWidget {
  final String letter;
  final String label;
  final String value;

  const _SmartCriterionRow({
    required this.letter,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              letter,
              style: AppTextStyles.labelSm.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.bodySm.copyWith(
                  color: context.textColor,
                ),
                children: [
                  TextSpan(
                    text: AppStrings.isEn(context) ? '$label: ' : '$label : ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
