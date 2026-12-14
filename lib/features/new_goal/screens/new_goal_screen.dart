import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_toast.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/smart_result_card.dart';

class NewGoalScreen extends StatefulWidget {
  const NewGoalScreen({super.key});

  @override
  State<NewGoalScreen> createState() => _NewGoalScreenState();
}

class _NewGoalScreenState extends State<NewGoalScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  final _aiService = AiService();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _showSmartResult = false;
  SmartGoalResult? _smartResult;
  int _exchangeCount = 0;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 250), () {
          _scrollToBottom();
        });
      }
    });
    _startConversation();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _startConversation() async {
    setState(() => _isLoading = true);

    try {
      final lang = context.read<LocaleProvider>().activeLanguageCode;
      final greeting = await _aiService.getInitialGreeting(language: lang);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(greeting));
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        final lang = context.read<LocaleProvider>().activeLanguageCode;
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(
            lang == 'en'
                ? 'Greetings, student. State your vision and ambition for this quarter.'
                : 'Salutations, élève. Expose-moi ta vision et ton ambition pour ce trimestre.',
          ));
        });
        _scrollToBottom();
      }
    }
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isLoading || _showSmartResult) return;

    _inputController.clear();

    setState(() {
      _messages.add(ChatMessage.user(text));
      _isLoading = true;
      _exchangeCount++;
    });

    _scrollToBottom();

    if (_exchangeCount >= 2) {
      await _generateSmartGoal(text);
      return;
    }

    try {
      final lang = context.read<LocaleProvider>().activeLanguageCode;
      final mentorReply = await _aiService.getNextQuestion(text, language: lang);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(mentorReply));
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        final lang = context.read<LocaleProvider>().activeLanguageCode;
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(
            lang == 'en'
                ? 'Push your reflection further. What is the key concrete result expected?'
                : 'Pousse ta réflexion un peu plus loin. Quel est le résultat concret attendu ?',
          ));
        });
        _scrollToBottom();
      }
    }
  }

  Future<void> _generateSmartGoal(String userVision) async {
    try {
      final lang = context.read<LocaleProvider>().activeLanguageCode;
      final result = await _aiService.reformulateSMART(userVision, language: lang);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _showSmartResult = true;
          _smartResult = result;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppToast.showError(context, AppStrings.smartGenerationErrorToast(context));
      }
    }
  }

  void _validateGoal() async {
    if (_smartResult == null) return;
    final goalProvider = context.read<GoalProvider>();
    final bool isNewUser = goalProvider.isFirstGoalCreation;

    await goalProvider.setGoalFromSmartResult(_smartResult!);

    if (mounted) {
      if (isNewUser) {
        await goalProvider.markFirstGoalCreated();
        if (mounted) {
          context.push('/paywall');
        }
      } else {
        AppToast.showXp(context, AppStrings.smartSavedToast(context));
        context.go('/dashboard');
      }
    }
  }

  void _retryGoal() {
    setState(() {
      _showSmartResult = false;
      _smartResult = null;
      _exchangeCount = 0;
    });
    _startConversation();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: context.borderColor),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 18, color: context.textColor),
          onPressed: () => context.go('/dashboard'),
        ),
        title: Text(
          AppStrings.mentorStrategy(context),
          style: AppTextStyles.title.copyWith(color: context.textColor),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildProgressHeader(),
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              children: [
                _buildMentorHeader(),
                const SizedBox(height: 24),
                ..._messages.map((msg) => _buildMessage(msg)),
                if (_isLoading) const LoadingBubble(),
                if (_showSmartResult && _smartResult != null)
                  SmartResultCard(
                    result: _smartResult!,
                    onValidate: _validateGoal,
                    onRetry: _retryGoal,
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildProgressHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: context.cardColor,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            AppStrings.initiaticDialogue(context),
            style: AppTextStyles.labelSm.copyWith(
              color: context.textColor,
              fontSize: 10,
              letterSpacing: 1.0,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: context.borderColor),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              AppStrings.masterAndStudent(context),
              style: AppTextStyles.labelSm.copyWith(
                color: context.subtitleColor,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMentorHeader() {
    return Column(
      children: [
        Image.asset(
          'Assets/Chat Mentor(Question).png',
          height: 130,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            AppStrings.masterStrategist(context),
            style: AppTextStyles.labelSm.copyWith(
              color: Colors.white,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          AppStrings.executiveMentor(context),
          style: AppTextStyles.headlineSm.copyWith(
            color: context.textColor,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          AppStrings.mentorHeaderSubtitle(context),
          style: AppTextStyles.bodyMd.copyWith(
            color: context.subtitleColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMessage(ChatMessage msg) {
    if (msg.sender == MessageSender.user) {
      return UserBubble(message: msg.text);
    }
    return MentorBubble(message: msg.text);
  }

  Widget _buildInputBar() {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + bottomInset,
      ),
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(
          top: BorderSide(color: context.borderColor),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_exchangeCount >= 1 && !_showSmartResult && !_isLoading)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  side: const BorderSide(color: AppColors.secondary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  minimumSize: const Size(double.infinity, 36),
                ),
                onPressed: () => _generateSmartGoal(
                  AppStrings.isEnRead(context)
                      ? 'Summary requested by the student'
                      : 'Synthèse demandée par l\'élève',
                ),
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: Text(AppStrings.generateSmartVision(context), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          Row(
            children: [
              Icon(Icons.edit_outlined, color: context.subtitleColor, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _inputController,
                  focusNode: _focusNode,
                  enabled: !_isLoading && !_showSmartResult,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: context.textColor,
                  ),
                  decoration: InputDecoration(
                    hintText: _showSmartResult
                        ? AppStrings.goalGeneratedHint(context)
                        : AppStrings.typeAnswer(context),
                    hintStyle: AppTextStyles.bodyMd.copyWith(
                      color: context.subtitleColor,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                  textInputAction: TextInputAction.send,
                  maxLines: null,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _sendMessage,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _isLoading || _showSmartResult
                        ? context.subtitleColor.withOpacity(0.3)
                        : (context.isDarkMode ? AppColors.secondary : AppColors.primary),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_upward_rounded,
                    color: context.isDarkMode && !_isLoading ? Colors.black : Colors.white,
                    size: 20,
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
