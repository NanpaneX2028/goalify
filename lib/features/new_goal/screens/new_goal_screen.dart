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
  final List<ChatMessage> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AiService _aiService = AiService();

  bool _isLoading = false;
  bool _showSmartResult = false;
  SmartGoalResult? _smartResult;
  String _rawGoal = '';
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
    if (text.isEmpty || _isLoading) return;

    if (_exchangeCount == 0) _rawGoal = text;

    _inputController.clear();
    setState(() {
      _messages.add(ChatMessage.user(text));
      _isLoading = true;
      _exchangeCount++;
    });
    _scrollToBottom();

    try {
      if (_exchangeCount >= 3) {
        await _generateSmartGoal(text);
      } else {
        await _askClarification(text);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _messages.add(ChatMessage.mentor(
            'Une perturbation est survenue. Réitère ta pensée.',
          ));
        });
      }
    }
  }

  Future<void> _askClarification(String userMessage) async {
    final response = await _aiService.getNextQuestion(userMessage);

    if (mounted) {
      setState(() {
        _isLoading = false;
        _messages.add(ChatMessage.mentor(response));
      });
      _scrollToBottom();
    }
  }

  Future<void> _generateSmartGoal(String lastMessage) async {
    setState(() {
      _isLoading = false;
      _messages.add(ChatMessage.mentor(
        'J\'ai perçu l\'essence de ton ambition. Je forge ton objectif SMART et ta roadmap initiatique...',
      ));
      _isLoading = true;
    });
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 1200));

    final result = await _aiService.reformulateSMART(_rawGoal.isNotEmpty ? _rawGoal : lastMessage);

    if (mounted) {
      setState(() {
        _isLoading = false;
        _smartResult = result;
        _showSmartResult = true;
      });
      _scrollToBottom();
    }
  }

  void _validateGoal() async {
    if (_smartResult != null && mounted) {
      await context.read<GoalProvider>().setGoalFromSmartResult(_smartResult!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Objectif activé avec succès ! +20 XP ⭐'),
              ],
            ),
            backgroundColor: const Color(0xFF166534),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: const Duration(seconds: 2),
          ),
        );
        context.go('/dashboard');
      }
    }
  }

  void _retryGoal() {
    setState(() {
      _messages.clear();
      _showSmartResult = false;
      _smartResult = null;
      _exchangeCount = 0;
      _rawGoal = '';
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.outline),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.onBackground),
          onPressed: () => context.go('/dashboard'),
        ),
        title: Text(
          'Mentor & Stratégie',
          style: AppTextStyles.title.copyWith(color: AppColors.onBackground),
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
      color: AppColors.surface,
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
              color: AppColors.onBackground,
              fontSize: 10,
              letterSpacing: 1.0,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outline),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Maître & Élève',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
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
                color: const Color(0xFFFEF3C7),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.secondary.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'Assets/Renard mascotte en hoodie violet.png',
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
            color: AppColors.primary,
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
            color: AppColors.onBackground,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Façonnons ensemble une ambition inébranlable.',
          style: AppTextStyles.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMessage(ChatMessage msg) {
    return switch (msg.type) {
      MessageType.text => msg.sender == MessageSender.mentor
          ? MentorBubble(text: msg.text)
          : UserBubble(text: msg.text),
      MessageType.loading => const LoadingBubble(),
      MessageType.smartResult => const SizedBox.shrink(),
    };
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
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.outline),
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
              const Icon(Icons.edit_outlined, color: AppColors.onSurfaceVariant, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _inputController,
                  enabled: !_isLoading && !_showSmartResult,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onBackground,
                  ),
                  decoration: InputDecoration(
                    hintText: _showSmartResult
                        ? 'Objectif généré ✓'
                        : 'Réponds à ton mentor...',
                    hintStyle: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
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
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isLoading || _showSmartResult
                        ? AppColors.outlineVariant
                        : AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_upward,
                    color: Colors.white,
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
