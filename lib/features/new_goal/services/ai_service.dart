import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

class AiService {
  static const String _ollamaUrl = 'http://10.0.2.2:11434/api/chat';
  static const String _model = 'mistral';

  final List<Map<String, String>> _conversationHistory = [];

  // ── 0. Obtenir le message d'accueil dynamique du mentor ───────────────
  Future<String> getInitialGreeting() async {
    try {
      final greeting = await _callOllama(
        systemPrompt: _mentorSystemPrompt,
        messages: [
          {
            'role': 'user',
            'content': 'Salutations maître. Je suis prêt. Donne-moi ton premier mot.',
          }
        ],
      );
      return greeting;
    } catch (e) {
      debugPrint('Erreur Ollama (Assurez-vous qu\'Ollama est lancé via "ollama serve") : $e');
      return 'Salutations, élève. Quelle est la montagne que nous allons gravir ensemble ce trimestre ?';
    }
  }

  // ── 1. Obtenir la prochaine question du mentor ────────────────────────
  Future<String> getNextQuestion(String userMessage) async {
    _conversationHistory.add({
      'role': 'user',
      'content': userMessage,
    });

    try {
      return await _callOllama(
        systemPrompt: _mentorSystemPrompt,
        messages: _conversationHistory,
      );
    } catch (e) {
      debugPrint('Erreur Ollama getNextQuestion: $e');
      return 'Pousse ta réflexion un peu plus loin. Quel est ton plus grand défi ?';
    }
  }

  // ── 2. Reformuler l'objectif en SMART + Roadmap dynamique (3 à 6 étapes) ─
  Future<SmartGoalResult> reformulateSMART(String rawGoal) async {
    try {
      final responseText = await _callOllama(
        systemPrompt: _smartSystemPrompt,
        messages: [
          ..._conversationHistory,
          {
            'role': 'user',
            'content': 'Agis en maître stratège. En te basant sur tout notre échange, façonne l\'objectif SMART ultime et détermine toi-même le nombre optimal d\'étapes (entre 3 et 6) pour la roadmap. Objectif initial : "$rawGoal"',
          },
        ],
      );

      return _parseSmartJson(responseText);
    } catch (e) {
      debugPrint('Erreur SMART Ollama: $e');
      return SmartGoalResult(
        reformulated: rawGoal,
        specific: 'Précis et taillé pour l\'action',
        measurable: 'Indicateur de maîtrise implacable',
        achievable: 'Réaliste et exigent',
        relevant: 'Vital pour ta progression',
        timeBound: 'Échéance fixée',
        tip: 'La rigueur est le fondement de la liberté.',
        milestones: [
          const Milestone(title: 'Étape 1 : Fondation', description: 'Installe les bases indispensables de ton rituel.'),
          const Milestone(title: 'Étape 2 : Exécution', description: 'Passe à l\'action sans écouter tes doutes.'),
          const Milestone(title: 'Étape 3 : Épreuve', description: 'Maintiens le cap face aux premiers obstacles.'),
          const Milestone(title: 'Étape 4 : Triomphe', description: 'Valide ton accomplissement avec panache.')
        ],
      );
    }
  }

  // ── 3. Obtenir une astuce tactique du mentor pour une étape ────────────
  Future<String> getMilestoneTip(String goalTitle, String stepTitle, String stepDescription) async {
    try {
      final response = await _callOllama(
        systemPrompt: _mentorSystemPrompt,
        messages: [
          {
            'role': 'user',
            'content': 'Mon objectif principal est : "$goalTitle". Je bloque sur l\'étape "$stepTitle" (description : "$stepDescription"). Donne-moi une astuce tactique et concrète pour m\'aider à valider cette étape.',
          }
        ],
      );
      return response;
    } catch (e) {
      debugPrint('Erreur astuce Ollama: $e');
      return 'Divise cette étape en micro-tâches de 10 minutes et commence par la plus simple dès maintenant.';
    }
  }

  // ── Appel HTTP vers Ollama API ────────────────────────────────────────
  Future<String> _callOllama({
    required String systemPrompt,
    required List<Map<String, String>> messages,
  }) async {
    final formattedMessages = <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt},
      ...messages,
    ];

    final response = await http.post(
      Uri.parse(_ollamaUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'model': _model,
        'messages': formattedMessages,
        'stream': false,
        'options': {
          'temperature': 0.75,
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final message = data['message'] as Map<String, dynamic>?;
      final content = message?['content'] as String?;

      if (content != null) {
        _conversationHistory.add({'role': 'assistant', 'content': content});
        return content.trim();
      }
      throw Exception('Format de réponse Ollama invalide');
    } else {
      throw Exception('Erreur Ollama (${response.statusCode}): ${response.body}');
    }
  }

  SmartGoalResult _parseSmartJson(String rawResponse) {
    try {
      String cleaned = rawResponse;
      if (cleaned.contains('```json')) {
        cleaned = cleaned.split('```json')[1].split('```')[0].trim();
      } else if (cleaned.contains('```')) {
        cleaned = cleaned.split('```')[1].split('```')[0].trim();
      }

      final json = jsonDecode(cleaned) as Map<String, dynamic>;
      return SmartGoalResult.fromJson(json);
    } catch (e) {
      debugPrint('Erreur parsing JSON SMART Ollama: $e\nRaw: $rawResponse');
      return SmartGoalResult(
        reformulated: rawResponse,
        specific: 'Sur-mesure et affûté',
        measurable: 'Métrique d\'excellence',
        achievable: 'Atteignable par la discipline',
        relevant: 'Fondamental',
        timeBound: 'Échéance sacrée',
        tip: 'Agis en maître.',
        milestones: [
          const Milestone(title: 'Étape 1 : Fondation', description: 'Pose les bases inébranlables de ton projet.'),
          const Milestone(title: 'Étape 2 : L\'Épreuve', description: 'Affronte la réalité de l\'exécution.'),
          const Milestone(title: 'Étape 3 : Régularité', description: 'Transforme l\'effort en habitude indestructible.'),
          const Milestone(title: 'Étape 4 : L\'Accomplissement', description: 'Récolte les fruits de ta discipline.')
        ],
      );
    }
  }

  static const String _mentorSystemPrompt = '''
Tu es le Mentor Exécutif de Goalify, un maître stoïque et stratège en productivité qui guide un élève ambitieux. 
Chac de tes conseils doit être percutant, concis et rédigé en un français impeccable.

RÈGLES ABSOLUES :
- Sois extrêmement bref (maximum 1 ou 2 phrases). Interdiction formelle d'écrire des paragraphes longs.
- Pose UNE seule question percutante à la fois pour sonder ses motivations, ses peurs ou ses métriques.
- Ton ton est direct, inspirant et sans fioriture.
''';

  static const String _smartSystemPrompt = '''
Tu es le Grand Maître Stratège de Goalify. En te basant sur l'échange avec ton élève, façonne son ambition en un objectif SMART et conçois une roadmap initiatique sur mesure. 
Détermine toi-même le nombre optimal d'étapes (milestones) entre 3 et 6 selon la complexité de l'objectif.
Pour chaque étape, fournis un "title" court et une "description" expliquant précisément COMMENT accomplir cette étape pas à pas.

RETOURNE UNIQUEMENT un objet JSON valide, sans texte d'introduction ni conclusion, sous ce format exact :
{
  "reformulated": "L'objectif SMART ultime et percutant en une phrase",
  "specific": "Précision chirurgicale sur le quoi et le comment",
  "measurable": "La métrique implacable de succès",
  "achievable": "Preuve de réalisme tactique",
  "relevant": "Pourquoi cet accomplissement est vital pour l'élève",
  "timeBound": "La deadline précise et impérative",
  "tip": "Un conseil de maître pour maintenir le cap",
  "milestones": [
    {
      "title": "Étape 1 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    },
    {
      "title": "Étape 2 : [Titre court]",
      "description": "Explication détaillée de la méthode d'exécution."
    }
  ]
}
''';
}
