import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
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
  final _aiService = AiService();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _showSmartResult = false;
  SmartGoalResult? _smartResult;
  int _exchangeCount = 0;

  @override
  void initState() {
    super.initState();
    _startConversation();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _startConversation() async {
    setState(() => _isLoading = true);

    try {
      final greeting = await _aiService.getInitialGreeting();
      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(greeting));
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(
            'Salutations, élève. Expose-moi ta vision et ton ambition pour ce trimestre.',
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
      final mentorReply = await _aiService.getNextQuestion(text);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(mentorReply));
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(
            'Pousse ta réflexion un peu plus loin. Quel est le résultat concret attendu ?',
          ));
        });
        _scrollToBottom();
      }
    }
  }

  Future<void> _generateSmartGoal(String userVision) async {
    try {
      final result = await _aiService.reformulateSMART(userVision);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _showSmartResult = true;
          _smartResult = result;
        });
        _scrollToBottom();

        // 🚀 NOUVEAU COMPTE : Affichage automatique du Paywall dès la première reformulation
        final goalProvider = context.read<GoalProvider>();
        if (goalProvider.isFirstGoalCreation) {
          await goalProvider.setGoalFromSmartResult(result);
          await goalProvider.markFirstGoalCreated();
          if (mounted) {
            context.push('/paywall');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la génération. Réessayez.')),
        );
      }
    }
  }

  void _validateGoal() async {
    if (_smartResult == null) return;
    final goalProvider = context.read<GoalProvider>();
    await goalProvider.setGoalFromSmartResult(_smartResult!);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Objectif SMART & Roadmap enregistrés avec succès ! 🎯'),
          duration: Duration(seconds: 2),
        ),
      );
      context.go('/dashboard');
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
          'Mentor & Stratégie',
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
            'DIALOGUE INITIATIQUE',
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
              'Maître & Élève',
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
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: context.isDarkMode ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.secondary.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'Assets/Pose 2.png',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bolt, color: Colors.white, size: 14),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'MAÎTRE STRATÈGE',
            style: AppTextStyles.labelSm.copyWith(
              color: Colors.white,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Ton Mentor Exécutif',
          style: AppTextStyles.headlineSm.copyWith(
            color: context.textColor,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Façonnons ensemble une ambition inébranlable.',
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
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).viewInsets.bottom,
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
                onPressed: () => _generateSmartGoal('Synthèse demandée par l\'élève'),
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: const Text('Prêt ? Générer la vision SMART & la Roadmap 🎯', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          Row(
            children: [
              Icon(Icons.edit_outlined, color: context.subtitleColor, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _inputController,
                  enabled: !_isLoading && !_showSmartResult,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: context.textColor,
                  ),
                  decoration: InputDecoration(
                    hintText: _showSmartResult
                        ? 'Objectif généré ✓'
                        : 'Réponds à ton mentor...',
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
