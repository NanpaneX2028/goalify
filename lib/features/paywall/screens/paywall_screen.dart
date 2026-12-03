import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  // 0 = Annuel (sélectionné par défaut), 1 = Mensuel
  int _selectedPlanIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        final user = goalProvider.user;

        return Scaffold(
          backgroundColor: AppColors.splashBackground,
          body: Stack(
            children: [
              // ── Fond Dégradé & Lueurs Obitales ───────────────────
              Container(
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
              ),

              // Halo lumineux derrière le header
              Positioned(
                top: -40,
                left: MediaQuery.of(context).size.width / 2 - 120,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.secondary.withOpacity(0.25),
                        blurRadius: 80,
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Contenu Scrollable ────────────────────────────────
              SafeArea(
                child: Column(
                  children: [
                    // Barre du haut : Bouton Fermer X
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star_rounded, color: AppColors.secondary, size: 14),
                                  SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '4.9/5 • +2 400 Membres',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                            ),
                            onPressed: () => context.pop(),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        children: [
                          // Héro Mascot Paywall (Agrandie & Libre)
                          Center(
                            child: Image.asset(
                              'Assets/Ecran Paywall.png',
                              height: 170,
                              fit: BoxFit.contain,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Grand Titre Héro
                          Text(
                            'Libérez votre Plein Potentiel',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.headlineLg.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Passez au Premium et recevez l\'accompagnement illimité du Maître Stratège.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMd.copyWith(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Card Endowment Effect (Rappel de possession)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white.withOpacity(0.15)),
                            ),
                            child: Row(
                              children: [
                                const Text('🛡️', style: TextStyle(fontSize: 26)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Protégez vos acquis',
                                        style: AppTextStyles.title.copyWith(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Niveau ${user.level} · ${user.xpPoints} XP accumulés · Streak ${user.streakDays}j',
                                        style: AppTextStyles.bodySm.copyWith(
                                          color: AppColors.secondary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Liste des Fonctionnalités Avancées
                          const _FeatureRow(icon: Icons.auto_awesome_rounded, text: 'Reformulation SMART par IA illimitée'),
                          const _FeatureRow(icon: Icons.picture_as_pdf_rounded, text: 'Rapport d\'analyse ADN psychologique en PDF'),
                          const _FeatureRow(icon: Icons.shield_rounded, text: '1 Protection de Série & Bouclier par mois'),
                          const _FeatureRow(icon: Icons.map_rounded, text: 'Quêtes & Arcs IA personnalisés (30 à 90 jours)'),
                          const _FeatureRow(icon: Icons.bolt_rounded, text: 'Accès prioritaire aux nouveautés IA'),

                          const SizedBox(height: 22),

                          // ── Choix des Formules ──────────────────────────────
                          Text(
                            'SÉLECTIONNEZ VOTRE FORMULE',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.labelSm.copyWith(
                              color: Colors.white.withOpacity(0.7),
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Formule 1 : Annuelle (Recommandée)
                          _PaywallOptionCard(
                            title: 'Formule Annuelle',
                            price: '59,99 € / an',
                            priceSub: 'soit 5,00 € / mois',
                            discountBadge: '-37% RÉDUCTION',
                            isPopular: true,
                            isSelected: _selectedPlanIndex == 0,
                            onTap: () => setState(() => _selectedPlanIndex = 0),
                          ),

                          const SizedBox(height: 10),

                          // Formule 2 : Mensuelle
                          _PaywallOptionCard(
                            title: 'Formule Mensuelle',
                            price: '7,99 € / mois',
                            priceSub: 'Facturé chaque mois',
                            isSelected: _selectedPlanIndex == 1,
                            onTap: () => setState(() => _selectedPlanIndex = 1),
                          ),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),

                    // ── Zone d'Action Sticky en bas (Sans RenderFlex Overflow) ──
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.card_giftcard_rounded, color: AppColors.secondary, size: 16),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '7 jours gratuits • Annulable à tout moment',
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySm.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.secondary,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 0,
                              ),
                              onPressed: () {
                                context.pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      _selectedPlanIndex == 0
                                          ? '7 jours gratuits activés sur l\'offre Annuelle ! 💎'
                                          : '7 jours gratuits activés sur l\'offre Mensuelle ! 💎',
                                    ),
                                    backgroundColor: const Color(0xFF166534),
                                  ),
                                );
                              },
                              child: Text(
                                _selectedPlanIndex == 0
                                    ? 'Activer mes 7 jours gratuits (59,99€/an)'
                                    : 'Activer mes 7 jours gratuits (7,99€/mois)',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                          ),

                          const SizedBox(height: 6),

                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            children: [
                              TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text('Restaurer mes achats', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11)),
                              ),
                              TextButton(
                                onPressed: () => context.push('/privacy-policy'),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text('Conditions & Confidentialité', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.secondary, size: 15),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMd.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaywallOptionCard extends StatelessWidget {
  final String title;
  final String price;
  final String priceSub;
  final String? discountBadge;
  final bool isPopular;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaywallOptionCard({
    required this.title,
    required this.price,
    required this.priceSub,
    this.discountBadge,
    this.isPopular = false,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withOpacity(0.15) : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.secondary : Colors.white.withOpacity(0.15),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Radio Circle
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.secondary : Colors.white.withOpacity(0.5),
                  width: 2,
                ),
                color: isSelected ? AppColors.secondary : Colors.transparent,
              ),
              child: isSelected ? const Icon(Icons.check, size: 13, color: Colors.black) : null,
            ),
            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.title.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (discountBadge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            discountBadge!,
                            style: const TextStyle(color: Colors.black, fontSize: 8.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    priceSub,
                    style: AppTextStyles.bodySm.copyWith(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            Text(
              price,
              style: AppTextStyles.headlineSm.copyWith(
                color: isSelected ? AppColors.secondary : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
