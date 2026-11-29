// ─────────────────────────────────────────────────────────────
// smart_result_card.dart — Carte du résultat SMART
//
// Affichée après que l'IA a reformulé l'objectif.
// Montre les 5 critères S.M.A.R.T. + un bouton pour valider.
// ─────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/chat_message.dart';

class SmartResultCard extends StatelessWidget {
  final SmartGoalResult result;
  final VoidCallback onValidate;   // Appelé quand l'user valide l'objectif
  final VoidCallback onRetry;      // Appelé quand l'user veut reformuler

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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── En-tête : Badge SMART ─────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'OBJECTIF S.M.A.R.T.',
                  style: AppTextStyles.labelSm.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              // Icône de validation (check vert)
              const Icon(Icons.verified, color: Color(0xFF22C55E), size: 20),
            ],
          ),

          const SizedBox(height: 12),

          // ── Objectif reformulé (le texte principal) ───
          Text(
            result.reformulated,
            style: AppTextStyles.title.copyWith(
              color: AppColors.onBackground,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 16),

          // ── Grille 2×2 des critères SMART ─────────────
          // On groupe les 5 critères en 2 colonnes
          // S + M | A + R | T seul en bas
          _SmartCriteria(
            items: [
              _SmartItem(letter: 'S', label: 'Spécifique',  text: result.specific),
              _SmartItem(letter: 'M', label: 'Mesurable',   text: result.measurable),
              _SmartItem(letter: 'A', label: 'Atteignable', text: result.achievable),
              _SmartItem(letter: 'R', label: 'Relevant',    text: result.relevant),
              _SmartItem(letter: 'T', label: 'Temporel',    text: result.timeBound),
            ],
          ),

          const SizedBox(height: 16),

          // ── Conseil personnalisé ───────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB), // Amber très clair
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.secondary.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline,
                    color: AppColors.secondary, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result.tip,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onBackground,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Boutons Valider / Reformuler ───────────────
          Row(
            children: [
              // Bouton secondaire : reformuler
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.outline),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: onRetry,
                  child: Text(
                    'Reformuler',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Bouton principal : valider et enregistrer
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  onPressed: onValidate,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Valider l\'objectif',
                        style: AppTextStyles.labelMd.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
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

// ── Grille des critères SMART ──────────────────────────────
class _SmartCriteria extends StatelessWidget {
  final List<_SmartItem> items;
  const _SmartCriteria({required this.items});

  @override
  Widget build(BuildContext context) {
    // On découpe en rangées de 2, sauf le dernier si impair
    final rows = <Widget>[];
    for (int i = 0; i < items.length; i += 2) {
      final isLast = i + 1 >= items.length;
      rows.add(
        Row(
          children: [
            Expanded(child: _SmartCell(item: items[i])),
            const SizedBox(width: 8),
            // Si dernier élément seul, on met un SizedBox pour l'aligner
            isLast
                ? const Expanded(child: SizedBox())
                : Expanded(child: _SmartCell(item: items[i + 1])),
          ],
        ),
      );
      if (!isLast || items.length % 2 == 0) {
        rows.add(const SizedBox(height: 8));
      }
    }
    return Column(children: rows);
  }
}

// Modèle interne d'un critère SMART
class _SmartItem {
  final String letter;
  final String label;
  final String text;
  const _SmartItem({
    required this.letter,
    required this.label,
    required this.text,
  });
}

// Cellule d'un critère SMART
class _SmartCell extends StatelessWidget {
  final _SmartItem item;
  const _SmartCell({required this.item});

  // Couleur de fond selon la lettre
  Color get _bgColor => switch (item.letter) {
    'S' => const Color(0xFFEFF6FF),
    'M' => const Color(0xFFF0FDF4),
    'A' => const Color(0xFFFFFBEB),
    'R' => const Color(0xFFFFF1F2),
    'T' => const Color(0xFFF5F3FF),
    _   => AppColors.surfaceContainerLow,
  };

  Color get _letterColor => switch (item.letter) {
    'S' => const Color(0xFF1E40AF),
    'M' => const Color(0xFF166534),
    'A' => const Color(0xFFB45309),
    'R' => const Color(0xFF991B1B),
    'T' => const Color(0xFF6D28D9),
    _   => AppColors.primary,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label "SPÉCIFIQUE", "MESURABLE"...
          Row(
            children: [
              Text(
                item.letter,
                style: AppTextStyles.labelSm.copyWith(
                  color: _letterColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  item.label.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: AppTextStyles.labelSm.copyWith(
                    color: _letterColor.withOpacity(0.7),
                    fontSize: 8,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.text,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onBackground,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
