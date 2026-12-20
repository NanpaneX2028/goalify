import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/revenue_cat_service.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_toast.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  int _selectedPlanIndex = 0;
  bool _isProcessing = false;

  void _openGooglePlaySubscriptions() async {
    const url = 'https://play.google.com/store/account/subscriptions';
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) AppToast.showInfo(context, url);
      }
    } catch (e) {
      if (mounted) AppToast.showInfo(context, url);
    }
  }

  Future<void> _handlePurchase(String userId) async {
    if (_isProcessing) return;

    final isEnLang = AppStrings.isEnRead(context);

    if (!RevenueCatService.isConfigured) {
      AppToast.showError(context, AppStrings.paymentsNotConfiguredToast(context));
      return;
    }

    setState(() => _isProcessing = true);
    try {
      await RevenueCatService.init(userId);
      final offerings = await RevenueCatService.getOfferings();
      final current = offerings?.current ?? (offerings?.all.isNotEmpty == true ? offerings?.all.values.first : null);

      Package? package = _selectedPlanIndex == 0 ? current?.annual : current?.monthly;

      if (package == null && current != null && current.availablePackages.isNotEmpty) {
        package = current.availablePackages.firstWhere(
          (p) => _selectedPlanIndex == 0 ? p.packageType == PackageType.annual : p.packageType == PackageType.monthly,
          orElse: () => current.availablePackages.first,
        );
      }

      if (package == null) {
        if (mounted) {
          AppToast.showError(
            context,
            AppStrings.isEnRead(context)
                ? 'No offering active in RevenueCat. Ensure an offering is set to CURRENT in RevenueCat.'
                : 'Aucune Offre active dans RevenueCat. Vérifiez que votre Offre est définie sur CURRENT dans RevenueCat.',
          );
        }
        return;
      }

      final success = await RevenueCatService.purchasePackage(package);
      if (!mounted) return;

      if (success) {
        final goalProvider = context.read<GoalProvider>();
        await goalProvider.setPremiumStatus(true);
        if (_selectedPlanIndex == 0) {
          NotificationService.scheduleTrialEndingReminder(isEn: isEnLang);
        }

        if (mounted) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/dashboard');
          }
          AppToast.showXp(
            context,
            AppStrings.trialActivatedToast(context, _selectedPlanIndex == 0),
            title: AppStrings.subscriptionActiveTitle(context),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        final errorStr = e.toString();
        if (errorStr.contains('USER_CANCELED') || errorStr.contains('userCancelled') || errorStr.contains('canceled')) {
          AppToast.showInfo(
            context,
            AppStrings.isEnRead(context) ? 'Purchase canceled.' : 'Achat annulé.',
          );
        } else {
          AppToast.showError(
            context,
            'Erreur d\'achat : $e',
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _handleRestore(String userId) async {
    if (_isProcessing) return;

    if (!RevenueCatService.isConfigured) {
      AppToast.showError(context, AppStrings.paymentsNotConfiguredToast(context));
      return;
    }

    setState(() => _isProcessing = true);
    try {
      await RevenueCatService.init(userId);
      final restored = await RevenueCatService.restorePurchases();
      if (!mounted) return;

      if (restored) {
        final goalProvider = context.read<GoalProvider>();
        await goalProvider.setPremiumStatus(true);

        if (mounted) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/dashboard');
          }
          AppToast.showXp(
            context,
            AppStrings.restoreSuccessToast(context),
            title: AppStrings.subscriptionActiveTitle(context),
          );
        }
      } else {
        AppToast.showInfo(context, AppStrings.restoreNoneToast(context));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, child) {
        final user = goalProvider.user;

        return Scaffold(
          backgroundColor: AppColors.splashBackground,
          body: Stack(
            children: [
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

              SafeArea(
                child: Column(
                  children: [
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
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.secondary, size: 14),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      AppStrings.paywallSocialProof(context),
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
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
                            onPressed: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/dashboard');
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        children: [
                          Center(
                            child: Image.asset(
                              'Assets/Ecran Paywall.png',
                              height: 170,
                              fit: BoxFit.contain,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            AppStrings.paywallTitle(context),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.headlineLg.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            AppStrings.paywallSubtitle(context),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMd.copyWith(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),

                          const SizedBox(height: 16),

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
                                        AppStrings.protectProgress(context),
                                        style: AppTextStyles.title.copyWith(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        AppStrings.protectProgressSub(context, user.level, user.xpPoints, user.streakDays),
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

                          _FeatureRow(icon: Icons.auto_awesome_rounded, text: AppStrings.paywallFeature1(context)),
                          _FeatureRow(icon: Icons.picture_as_pdf_rounded, text: AppStrings.paywallFeature2(context)),
                          _FeatureRow(icon: Icons.shield_rounded, text: AppStrings.paywallFeature3(context)),
                          _FeatureRow(icon: Icons.map_rounded, text: AppStrings.paywallFeature4(context)),
                          _FeatureRow(icon: Icons.bolt_rounded, text: AppStrings.paywallFeature5(context)),

                          const SizedBox(height: 22),

                          if (goalProvider.isPremium) ...[
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.secondary, width: 2),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.stars_rounded, color: AppColors.secondary, size: 48),
                                  const SizedBox(height: 12),
                                  Text(
                                    AppStrings.isEn(context) ? 'Goalify Premium Active 💎' : 'Statut Goalify Premium Actif 💎',
                                    style: AppTextStyles.headlineSm.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    AppStrings.isEn(context)
                                        ? 'Your subscription is active. You have unlimited access to your AI Mentor and all features.'
                                        : 'Votre abonnement est actif. Vous bénéficiez de l\'accompagnement illimité du Maître Stratège et de toutes les fonctionnalités.',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodySm.copyWith(color: Colors.white.withOpacity(0.8)),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            Text(
                              AppStrings.chooseYourPlan(context),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.labelSm.copyWith(
                                color: Colors.white.withOpacity(0.7),
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _PaywallOptionCard(
                              title: AppStrings.annualPlan(context),
                              price: AppStrings.annualPrice(context),
                              priceSub: AppStrings.billedAnually(context),
                              discountBadge: AppStrings.discountBadge(context),
                              isPopular: true,
                              isSelected: _selectedPlanIndex == 0,
                              onTap: () => setState(() => _selectedPlanIndex = 0),
                            ),
                            const SizedBox(height: 10),
                            _PaywallOptionCard(
                              title: AppStrings.monthlyPlan(context),
                              price: AppStrings.monthlyPrice(context),
                              priceSub: AppStrings.billedMonthly(context),
                              isSelected: _selectedPlanIndex == 1,
                              onTap: () => setState(() => _selectedPlanIndex = 1),
                            ),
                          ],

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (goalProvider.isPremium)
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.secondary,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                onPressed: _openGooglePlaySubscriptions,
                                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                                label: Text(
                                  AppStrings.isEn(context) ? 'Manage Subscription on Google Play' : 'Gérer mon abonnement sur Google Play',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                            )
                          else ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _selectedPlanIndex == 0 ? Icons.card_giftcard_rounded : Icons.bolt_rounded,
                                  color: AppColors.secondary,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    _selectedPlanIndex == 0
                                        ? AppStrings.freeTrialBanner(context)
                                        : (AppStrings.isEn(context)
                                            ? 'No commitment • Cancel anytime'
                                            : 'Sans engagement • Annulable à tout moment'),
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
                                onPressed: _isProcessing ? null : () => _handlePurchase(user.id),
                                child: _isProcessing
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.black,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        _selectedPlanIndex == 0
                                            ? AppStrings.activateFreeTrial(
                                                context,
                                                AppStrings.annualPriceShort(context),
                                              )
                                            : (AppStrings.isEn(context)
                                                ? 'Subscribe Monthly (${AppStrings.monthlyPriceShort(context)})'
                                                : 'S\'abonner au plan mensuel (${AppStrings.monthlyPriceShort(context)})'),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 6),

                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            children: [
                              TextButton(
                                onPressed: _isProcessing ? null : () => _handleRestore(user.id),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(AppStrings.restorePurchases(context), style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11)),
                              ),
                              TextButton(
                                onPressed: () => context.push('/terms-of-service'),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(AppStrings.isEn(context) ? 'Terms' : 'CGU', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11)),
                              ),
                              TextButton(
                                onPressed: () => context.push('/privacy-policy'),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(AppStrings.isEn(context) ? 'Privacy' : 'Confidentialité', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11)),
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
