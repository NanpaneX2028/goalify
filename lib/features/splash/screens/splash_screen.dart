import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late final Animation<double> _progressAnimation;

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  int _displayPercent = 0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startSequence();
  }

  void _setupAnimations() {
    _progressController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2500));

    _progressAnimation = CurvedAnimation(
        parent: _progressController, curve: Curves.easeInOut);

    _progressAnimation.addListener(() {
      setState(() {
        _displayPercent = (_progressAnimation.value * 100).round();
      });
    });

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
  }

  void _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _fadeController.forward();
    _progressController.forward();

    await _progressController.forward();
    await Future.delayed(const Duration(milliseconds: 400));

    if (mounted) {
      context.go('/dashboard');
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.splashBackground,
              AppColors.splashBackgroundEnd,
            ],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  _buildHeader(),
                  const Spacer(flex: 2),
                  _buildMascot(size),
                  const SizedBox(height: 16),
                  _buildMentorBadge(),
                  const SizedBox(height: 24),
                  _buildAppName(),
                  const SizedBox(height: 12),
                  _buildTagline(),
                  const SizedBox(height: 20),
                  _buildTags(),
                  const Spacer(flex: 3),
                  _buildProgressionSection(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF22C55E),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'FOCUS & TRUST',
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.splashTextPrimary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'V1',
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.splashTextSecondary,
              fontSize: 10,
            ),
          )
        ],
      ),
    );
  }

  // Logo G orbital flottant directement sur le fond sans cercle blanc
  Widget _buildMascot(Size size) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Anneau lumineux extérieur
        Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.secondary.withOpacity(0.25),
              width: 1.5,
            ),
          ),
        ),

        // Halo violet orbital en arrière-plan
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8B5CF6).withOpacity(0.4),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
        ),

        // Le logo G orbital flottant en toute transparence (sans aucun fond blanc)
        Image.asset(
          'Assets/Logo G orbital aux teintes violettes.png',
          width: 140,
          height: 140,
          fit: BoxFit.contain,
        ),
      ],
    );
  }

  Widget _buildMentorBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.splashBadgeBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.splashBadgeBorder.withOpacity(0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified_outlined,
            color: AppColors.secondary,
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            'IA SMART MENTOR CONNECTÉ',
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.secondary,
              fontSize: 11,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppName() {
    return Text(
      'Goalify',
      style: AppTextStyles.headlineLg.copyWith(
        color: AppColors.splashTextPrimary,
        fontSize: 38,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildTagline() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Text(
        'Forgez vos objectifs SMART avec l\'IA et la Gamification.',
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMd.copyWith(
          color: AppColors.splashTextSecondary,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildTags() {
    final tags = ['SMART', 'XP & STREAKS', 'MENTOR IA'];
    return Wrap(
      spacing: 8,
      children: tags.map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          child: Text(
            tag,
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.splashTextSecondary,
              fontSize: 9,
              letterSpacing: 0.8,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProgressionSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Initialisation de votre sanctuaire...',
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.splashTextSecondary,
                  fontSize: 11,
                ),
              ),
              Text(
                '$_displayPercent%',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _progressAnimation.value,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
