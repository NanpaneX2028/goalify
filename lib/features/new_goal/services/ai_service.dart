import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';
import '../models/chat_message.dart';

class AiService {
  final List<Map<String, String>> _conversationHistory = [];

  // ── 0. Obtenir le message d'accueil dynamique du mentor ───────────────
  Future<String> getInitialGreeting() async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/ai/mentor-question'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userMessage': 'Salutations maître. Je me tiens prêt à débuter mon apprentissage.',
          'messages': [],
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['question'] as String? ?? 'Salutations élève. Quelle est ta vision ?';
      }
    } catch (e) {
      debugPrint('Fallback local initial greeting: $e');
    }

    return 'Salutations, élève. Quelle est la montagne que nous allons gravir ensemble ce trimestre ?';
  }

  // ── 1. Obtenir la prochaine question du mentor ────────────────────────
  Future<String> getNextQuestion(String userMessage) async {
    _conversationHistory.add({
      'role': 'user',
      'content': userMessage,
    });

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/ai/mentor-question'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'messages': _conversationHistory,
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final question = data['question'] as String?;
        if (question != null) {
          _conversationHistory.add({'role': 'assistant', 'content': question});
          return question;
        }
      }
    } catch (e) {
      debugPrint('Fallback local getNextQuestion: $e');
    }

    return 'Pousse ta réflexion un peu plus loin. Quel est ton plus grand défi ?';
  }

  // ── 2. Reformuler l'objectif en SMART + Roadmap dynamique (Backend Railway)
  Future<SmartGoalResult> reformulateSMART(String rawGoal) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/ai/reformulate-smart'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'messages': _conversationHistory,
          'rawGoal': rawGoal,
        }),
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final smartJson = data['smartResult'] as Map<String, dynamic>?;
        if (smartJson != null) {
          return SmartGoalResult.fromJson(smartJson);
        }
      }
    } catch (e) {
      debugPrint('Fallback local reformulateSMART: $e');
    }

    // Fallback local sécurisé
    return SmartGoalResult(
      reformulated: 'Atteindre avec succès : "$rawGoal" en suivant une discipline de maître pendant 30 jours.',
      specific: 'Engagement absolu et ciblé sur le résultat clé',
      measurable: 'Suivi quotidien rigoureux validé',
      achievable: 'Calibré sur vos forces par le maître',
      relevant: 'Aligné avec votre destinée et vos ambitions',
      timeBound: 'Échéance impérative fixée à 30 jours',
      tip: 'Écoute la voix de la discipline plutôt que celle de la facilité.',
      milestones: [
        const Milestone(title: 'Étape 1 : Purification & Cadrage', description: 'Élimine les distractions et définis ton sanctuaire de travail.'),
        const Milestone(title: 'Étape 2 : L\'Épreuve du Feu', description: 'Accomplis 7 sessions consécutives sans un seul jour de relâchement.'),
        const Milestone(title: 'Étape 3 : Maîtrise & Rythme', description: 'Augmente la cadence et surmonte ton premier vrai plateau de fatigue.'),
        const Milestone(title: 'Étape 4 : L\'Ascension Finale', description: 'Réalise l\'ultime épreuve et récolte les fruits de ta constance.')
      ],
    );
  }

  // ── 3. Obtenir une astuce tactique du mentor ─────────────────────────
  Future<String> getMilestoneTip(String goalTitle, String stepTitle, String stepDescription) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/ai/mentor-question'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'messages': [
            {
              'role': 'user',
              'content': 'Mon objectif principal est : "$goalTitle". Je bloque sur l\'étape "$stepTitle" (description : "$stepDescription"). Donne-moi une astuce tactique et concrète pour m\'aider à valider cette étape.',
            }
          ],
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final tip = data['question'] as String?;
        if (tip != null) return tip;
      }
    } catch (e) {
      debugPrint('Fallback local getMilestoneTip: $e');
    }

    return 'Divise cette étape en micro-tâches de 10 minutes et commence par la plus simple dès maintenant.';
  }
}
