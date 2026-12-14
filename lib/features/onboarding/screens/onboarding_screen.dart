import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  int _currentQuestionIndex = 0;
  bool _isAnalyzing = false;

  // Stocke les choix sélectionnés pour chaque question (1 ou plusieurs choix)
  final Map<int, Set<int>> _selectedOptions = {
    0: {},
    1: {},
    2: {},
  };

  late AnimationController _analysisController;
  late Animation<double> _analysisProgress;
  int _analysisStep = 0;

  @override
  void initState() {
    super.initState();
    _analysisController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _analysisProgress = CurvedAnimation(
      parent: _analysisController,
      curve: Curves.easeInOut,
    )..addListener(() {
        final val = _analysisProgress.value;
        if (val > 0.33 && _analysisStep < 1) {
          setState(() => _analysisStep = 1);
        } else if (val > 0.66 && _analysisStep < 2) {
          setState(() => _analysisStep = 2);
        } else if (val >= 0.98 && _analysisStep < 3) {
          setState(() => _analysisStep = 3);
        }
      });
  }

  @override
  void dispose() {
    _analysisController.dispose();
    super.dispose();
  }

  void _toggleOption(int optionIndex) {
    setState(() {
      final set = _selectedOptions[_currentQuestionIndex]!;
      if (set.contains(optionIndex)) {
        set.remove(optionIndex);
      } else {
        set.add(optionIndex);
      }
    });
  }

  void _nextStep() {
    final currentSelection = _selectedOptions[_currentQuestionIndex]!;
    if (currentSelection.isEmpty) return;

    if (_currentQuestionIndex < 2) {
      setState(() => _currentQuestionIndex++);
    } else {
      _startAnalysisTransition();
    }
  }

  void _startAnalysisTransition() {
    setState(() {
      _isAnalyzing = true;
      _analysisStep = 0;
    });

    _analysisController.forward();

    Timer(const Duration(milliseconds: 2800), () {
      if (mounted) {
        context.go('/register');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEn = AppStrings.isEn(context);

    if (_isAnalyzing) {
      return _buildAnalysisView(isEn);
    }

    final questions = _getQuestions(isEn);
    final currentQuestion = questions[_currentQuestionIndex];
    final currentSet = _selectedOptions[_currentQuestionIndex]!;
    final canProceed = currentSet.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Barre supérieure : Bouton Se connecter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(
                      3,
                      (index) => Container(
                        margin: const EdgeInsets.only(right: 6),
                        width: index == _currentQuestionIndex ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: index <= _currentQuestionIndex
                              ? AppColors.secondary
                              : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(
                      isEn ? 'Already a user? Sign In' : 'Déjà un compte ? Connexion',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Étape badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
                      ),
                      child: Text(
                        isEn
                            ? 'QUESTION ${_currentQuestionIndex + 1} / 3'
                            : 'QUESTION ${_currentQuestionIndex + 1} SUR 3',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Titre de la question
                    Text(
                      currentQuestion.question,
                      style: AppTextStyles.headlineLg.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      isEn
                          ? 'Select one or multiple choices that match your mindset:'
                          : 'Sélectionnez un ou plusieurs choix selon votre vision :',
                      style: AppTextStyles.bodySm.copyWith(
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Liste des options sous forme de cartes cliquables
                    ...List.generate(currentQuestion.options.length, (index) {
                      final option = currentQuestion.options[index];
                      final isSelected = currentSet.contains(index);

                      return GestureDetector(
                        onTap: () => _toggleOption(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF2E1065)
                                : Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.secondary
                                  : Colors.white.withOpacity(0.12),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                option.emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  option.text,
                                  style: AppTextStyles.bodyMd.copyWith(
                                    color: isSelected ? Colors.white : Colors.white.withOpacity(0.85),
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ),
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected ? AppColors.secondary : Colors.transparent,
                                  border: isSelected
                                      ? null
                                      : Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                                ),
                                child: isSelected
                                    ? const Icon(Icons.check_rounded, color: Colors.black, size: 16)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Bouton de validation
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canProceed ? AppColors.secondary : Colors.white.withOpacity(0.15),
                    foregroundColor: canProceed ? Colors.black : Colors.white.withOpacity(0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: canProceed ? 4 : 0,
                  ),
                  onPressed: canProceed ? _nextStep : null,
                  child: Text(
                    _currentQuestionIndex == 2
                        ? (isEn ? 'Analyze & Continue' : 'Analyser & Continuer')
                        : (isEn ? 'Next Question' : 'Question Suivante'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisView(bool isEn) {
    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withOpacity(0.5),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Image.asset(
                  'Assets/Chat Mentor(réflexion).png',
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 32),

              Text(
                isEn
                    ? 'Analyzing your responses...'
                    : 'Analyse de vos réponses...',
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineLg.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                isEn
                    ? 'Personalizing your SMART AI Mentor & Tailored Roadmap'
                    : 'Personnalisation de votre Mentor IA & Cadrage sur-mesure',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),

              const SizedBox(height: 32),

              // Checklist d'analyse
              _buildAnalysisStepItem(
                isEn ? 'Discipline & ambition profile calibrated' : 'Profil de discipline & ambition calibré',
                _analysisStep >= 1,
              ),
              const SizedBox(height: 12),
              _buildAnalysisStepItem(
                isEn ? 'Obstacles & action levers mapped' : 'Leviers d\'action & freins cartographiés',
                _analysisStep >= 2,
              ),
              const SizedBox(height: 12),
              _buildAnalysisStepItem(
                isEn ? 'SMART Mentor initialized & ready' : 'Mentor IA SMART prêt pour votre 1er objectif',
                _analysisStep >= 3,
              ),

              const SizedBox(height: 40),

              // Barre de progression
              AnimatedBuilder(
                animation: _analysisProgress,
                builder: (context, child) {
                  final percent = (_analysisProgress.value * 100).round();
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEn ? 'Optimization...' : 'Optimisation...',
                            style: AppTextStyles.labelSm.copyWith(color: Colors.white.withOpacity(0.6)),
                          ),
                          Text(
                            '$percent%',
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: _analysisProgress.value,
                          minHeight: 8,
                          backgroundColor: Colors.white.withOpacity(0.12),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisStepItem(String text, bool isDone) {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone ? const Color(0xFF22C55E) : Colors.white.withOpacity(0.1),
          ),
          child: isDone
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySm.copyWith(
              color: isDone ? Colors.white : Colors.white.withOpacity(0.4),
              fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  List<_QuestionData> _getQuestions(bool isEn) {
    if (isEn) {
      return [
        _QuestionData(
          question: 'What is a goal according to you?',
          options: [
            _OptionData('🎯', 'A dream with a specific deadline'),
            _OptionData('🤝', 'A strong commitment to myself'),
            _OptionData('🗺️', 'A clear roadmap to achieve success'),
            _OptionData('🧭', 'A compass to stay focused and on track'),
          ],
        ),
        _QuestionData(
          question: 'What does it take to achieve your goal?',
          options: [
            _OptionData('⚡', 'Daily discipline and action'),
            _OptionData('📐', 'A structured & SMART action plan'),
            _OptionData('🧙‍♂️', 'Support & guidance from a great mentor'),
            _OptionData('🔥', 'Consistency despite all obstacles'),
          ],
        ),
        _QuestionData(
          question: 'What could personally hold you back?',
          options: [
            _OptionData('⏳', 'Procrastination and delay'),
            _OptionData('📋', 'Lack of structure and organization'),
            _OptionData('📉', 'Loss of motivation over time'),
            _OptionData('❓', 'Not knowing where or how to start'),
          ],
        ),
      ];
    }

    return [
      _QuestionData(
        question: 'Pour vous, c\'est quoi un objectif ?',
        options: [
          _OptionData('🎯', 'Un rêve avec une date limite précise'),
          _OptionData('🤝', 'Un engagement fort envers moi-même'),
          _OptionData('🗺️', 'Une feuille de route claire pour réussir'),
          _OptionData('🧭', 'Un cap pour ne pas perdre le nord'),
        ],
      ),
      _QuestionData(
        question: 'Qu\'est-ce qu\'il faut selon vous pour atteindre son objectif ?',
        options: [
          _OptionData('⚡', 'De la discipline au quotidien'),
          _OptionData('📐', 'Un plan d\'action structuré & SMART'),
          _OptionData('🧙‍♂️', 'Du soutien & les conseils d\'un bon mentor'),
          _OptionData('🔥', 'De la constance malgré les obstacles'),
        ],
      ),
      _QuestionData(
        question: 'Qu\'est-ce qui peut vous freiner personnellement ?',
        options: [
          _OptionData('⏳', 'La procrastination'),
          _OptionData('📋', 'Le manque d\'organisation'),
          _OptionData('📉', 'La perte de motivation avec le temps'),
          _OptionData('❓', 'Ne pas savoir par quoi commencer'),
        ],
      ),
    ];
  }
}

class _QuestionData {
  final String question;
  final List<_OptionData> options;

  _QuestionData({required this.question, required this.options});
}

class _OptionData {
  final String emoji;
  final String text;

  _OptionData(this.emoji, this.text);
}
