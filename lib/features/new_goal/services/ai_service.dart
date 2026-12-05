import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';
import '../models/chat_message.dart';

class AiService {
  final List<Map<String, String>> _conversationHistory = [];

  // ── 0. Obtenir le message d'accueil dynamique du mentor ───────────────
  Future<String> getInitialGreeting({String language = 'fr'}) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/ai/mentor-question'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userMessage': language == 'en'
              ? 'Greetings master. I am ready to begin my learning.'
              : 'Salutations maître. Je me tiens prêt à débuter mon apprentissage.',
          'messages': [],
          'language': language,
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['question'] as String? ?? (language == 'en' ? 'Greetings student. What is your vision?' : 'Salutations élève. Quelle est ta vision ?');
      }
    } catch (e) {
      debugPrint('Fallback local initial greeting: $e');
    }

    return language == 'en'
        ? 'Greetings, student. What mountain shall we conquer together this quarter?'
        : 'Salutations, élève. Quelle est la montagne que nous allons gravir ensemble ce trimestre ?';
  }

  // ── 1. Obtenir la prochaine question du mentor ────────────────────────
  Future<String> getNextQuestion(String userMessage, {String language = 'fr'}) async {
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
          'language': language,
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

    return language == 'en'
        ? 'Push your reflection further. What is your key challenge?'
        : 'Pousse ta réflexion un peu plus loin. Quel est ton plus grand défi ?';
  }

  // ── 2. Reformulate SMART Goal (Minimum 8 Jalons Bilingue) ─────────────
  Future<SmartGoalResult> reformulateSMART(String rawGoal, {String language = 'fr'}) async {
    final bool isEn = language == 'en';

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/ai/reformulate-smart'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'messages': _conversationHistory,
          'rawGoal': rawGoal,
          'language': language,
        }),
      ).timeout(const Duration(seconds: 15));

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

    // Fallback local avec au moins 8 jalons bilingues
    return SmartGoalResult(
      reformulated: isEn ? 'Successfully achieve: "$rawGoal" with master discipline in 8 steps.' : 'Atteindre avec succès : "$rawGoal" en suivant une discipline de maître sur 8 étapes.',
      specific: isEn ? 'Precise and built for action' : 'Engagement absolu et ciblé sur le résultat clé',
      measurable: isEn ? 'Rigorous daily tracking' : 'Suivi quotidien rigoureux validé',
      achievable: isEn ? 'Calibrated to your strengths' : 'Calibré sur vos forces par le maître',
      relevant: isEn ? 'Aligned with your growth' : 'Aligné avec votre destinée et vos ambitions',
      timeBound: isEn ? 'Deadline set to 60 days' : 'Échéance impérative fixée à 60 jours',
      tip: isEn ? 'Listen to discipline over comfort.' : 'Écoute la voix de la discipline plutôt que celle de la facilité.',
      milestones: isEn
          ? [
              const Milestone(title: 'Step 1: Diagnostic & Setup', description: 'Eliminate distractions and set up your core workspace.'),
              const Milestone(title: 'Step 2: Strategy & Tools', description: 'Configure your tools and daily execution method.'),
              const Milestone(title: 'Step 3: The Trial of Fire', description: 'Complete your first streak of sessions with consistency.'),
              const Milestone(title: 'Step 4: First Discipline Level', description: 'Stabilize your pace and overcome initial friction.'),
              const Milestone(title: 'Step 5: Acceleration & Focus', description: 'Increase workload and operational accuracy.'),
              const Milestone(title: 'Step 6: Mastering Obstacles', description: 'Overcome setbacks using mentor tactics.'),
              const Milestone(title: 'Step 7: Consolidating Wins', description: 'Secure your results and prepare for final milestone.'),
              const Milestone(title: 'Step 8: Ultimate Triumph', description: 'Achieve your final goal and claim your SMART victory.'),
            ]
          : [
              const Milestone(title: 'Étape 1 : Diagnostic & Purification', description: 'Éliminez les distractions et posez le sanctuaire de travail.'),
              const Milestone(title: 'Étape 2 : Stratégie & Outillage', description: 'Configurez les outils et la méthode d\'exécution quotidienne.'),
              const Milestone(title: 'Étape 3 : L\'Épreuve du Feu', description: 'Accomplissez vos premières sessions avec régularité.'),
              const Milestone(title: 'Étape 4 : Premier Palier de Discipline', description: 'Stabilisez votre rythme et surmontez la résistance initiale.'),
              const Milestone(title: 'Étape 5 : Accélération & Intensité', description: 'Augmentez la charge de travail et la précision opérationnelle.'),
              const Milestone(title: 'Étape 6 : Maîtrise des Obstacles', description: 'Surmontez les imprévus avec les tactiques du mentor.'),
              const Milestone(title: 'Étape 7 : Consolidation des Acquis', description: 'Sécurisez vos résultats et préparez l\'assaut final.'),
              const Milestone(title: 'Étape 8 : L\'Ascension Ultime', description: 'Réalisez l\'ultime épreuve et récoltez la victoire SMART.'),
            ],
    );
  }

  // ── 3. Obtenir une astuce tactique du mentor ─────────────────────────
  Future<String> getMilestoneTip(String goalTitle, String stepTitle, String stepDescription, {String language = 'fr'}) async {
    final bool isEn = language == 'en';
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/ai/mentor-question'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'messages': [
            {
              'role': 'user',
              'content': isEn
                  ? 'My main goal is: "$goalTitle". I am stuck on step "$stepTitle" (description: "$stepDescription"). Give me a concrete tactical tip to complete this step.'
                  : 'Mon objectif principal est : "$goalTitle". Je bloque sur l\'étape "$stepTitle" (description : "$stepDescription"). Donne-moi une astuce tactique et concrète pour m\'aider à valider cette étape.',
            }
          ],
          'language': language,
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

    return isEn
        ? 'Break this step into 10-minute micro-tasks and start with the simplest one now.'
        : 'Divise cette étape en micro-tâches de 10 minutes et commence par la plus simple dès maintenant.';
  }
}
