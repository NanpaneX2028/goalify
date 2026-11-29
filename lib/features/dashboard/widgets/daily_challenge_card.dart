import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/dashboard_models.dart';

class DailyChallengeCard extends StatelessWidget {
  final DailyChallenge challenge;
  final bool isCompleted;
  final VoidCallback? onComplete;

  const DailyChallengeCard({
    super.key,
    required this.challenge,
    required this.isCompleted,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFF1E293B) : AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Ligne 1 : Label + Status/Timer ─────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DÉFI QUOTIDIEN',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.secondary,
                  letterSpacing: 1.2,
                ),
              ),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCompleted ? Icons.check_circle : Icons.access_time,
                      color: isCompleted ? const Color(0xFF22C55E) : Colors.white.withOpacity(0.6),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isCompleted ? 'Complété aujourd\'hui !' : 'Restant : ${challenge.timeRemaining}',
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm.copyWith(
                          color: isCompleted ? const Color(0xFF22C55E) : Colors.white.withOpacity(0.6),
                          fontWeight: isCompleted ? FontWeight.w600 : FontWeight.normal,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Ligne 2 : Titre du défi ──────────────────────
          Text(
            challenge.title,
            style: AppTextStyles.headlineSm.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 12),

          // ── Ligne 3 : Badges + Actions ────────────────────
          // Wrap empêche les overflows d'écran sur les téléphones étroits
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _ChipBadge(
                icon: isCompleted ? Icons.check : Icons.bolt,
                label: isCompleted ? 'Gain : +${challenge.xpReward} XP' : '+${challenge.xpReward} XP',
                iconColor: AppColors.secondary,
                textColor: Colors.white,
                bgColor: Colors.white.withOpacity(0.12),
              ),
              if (challenge.hasStreakProtection)
                _ChipBadge(
                  icon: Icons.shield_outlined,
                  label: 'Protection Série',
                  iconColor: Colors.white.withOpacity(0.7),
                  textColor: Colors.white.withOpacity(0.7),
                  bgColor: Colors.white.withOpacity(0.08),
                ),
              if (!isCompleted)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  onPressed: onComplete,
                  child: const Text(
                    'Compléter',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF22C55E)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, color: Color(0xFF22C55E), size: 14),
                      SizedBox(width: 4),
                      Text('FAIT', style: TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.bold, fontSize: 11)),
                    ],
                  ),
                ),
              GestureDetector(
                onTap: () => context.push('/create-goal'),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChipBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final Color bgColor;

  const _ChipBadge({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 13),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: textColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
