// ─────────────────────────────────────────────────────────────
// chat_message.dart — Modèle d'un message dans le chat IA
// ─────────────────────────────────────────────────────────────

enum MessageSender { mentor, user }
enum MessageType { text, smartResult, loading }

class ChatMessage {
  final String id;
  final MessageSender sender;
  final MessageType type;
  final String text;
  final SmartGoalResult? smartResult;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    this.type = MessageType.text,
    this.smartResult,
  }) : createdAt = DateTime.now();

  factory ChatMessage.mentor(String text) => ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.mentor,
        text: text,
      );

  factory ChatMessage.user(String text) => ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_user',
        sender: MessageSender.user,
        text: text,
      );

  factory ChatMessage.loading() => ChatMessage(
        id: 'loading',
        sender: MessageSender.mentor,
        text: '',
        type: MessageType.loading,
      );

  factory ChatMessage.smartResult(SmartGoalResult result) => ChatMessage(
        id: 'smart_${DateTime.now().millisecondsSinceEpoch}',
        sender: MessageSender.mentor,
        text: result.reformulated,
        type: MessageType.smartResult,
        smartResult: result,
      );
}

// ── Modèle d'une étape clé (Milestone) avec explication ───
class Milestone {
  final String title;
  final String description;

  const Milestone({
    required this.title,
    required this.description,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      title: json['title'] as String? ?? 'Étape clé',
      description: json['description'] as String? ?? 'Suivez cette étape avec rigueur.',
    );
  }
}

// ── Résultat SMART retourné par l'IA avec Roadmap ────────
class SmartGoalResult {
  final String reformulated;
  final String specific;
  final String measurable;
  final String achievable;
  final String relevant;
  final String timeBound;
  final String tip;
  final List<Milestone> milestones; // Étapes concrètes avec explications

  const SmartGoalResult({
    required this.reformulated,
    required this.specific,
    required this.measurable,
    required this.achievable,
    required this.relevant,
    required this.timeBound,
    required this.tip,
    required this.milestones,
  });

  factory SmartGoalResult.fromJson(Map<String, dynamic> json) {
    var rawMilestones = json['milestones'] as List<dynamic>?;
    List<Milestone> parsedMilestones = rawMilestones != null
        ? rawMilestones.map((e) {
            if (e is Map<String, dynamic>) {
              return Milestone.fromJson(e);
            } else if (e is String) {
              return Milestone(title: e, description: 'Action recommandée pour réussir cette étape.');
            }
            return const Milestone(title: 'Étape', description: 'Suivez cette étape.');
          }).toList()
        : [
            const Milestone(title: 'Étape 1 : Diagnostic', description: 'Posez les bases de votre démarche.'),
            const Milestone(title: 'Étape 2 : Action pilote', description: 'Réalisez une première session concrète.'),
            const Milestone(title: 'Étape 3 : Régularité', description: 'Maintenez le rythme sur la durée.'),
            const Milestone(title: 'Étape 4 : Succès final', description: 'Validez votre objectif atteint.'),
          ];

    return SmartGoalResult(
      reformulated: json['reformulated'] as String? ?? '',
      specific:     json['specific']     as String? ?? '',
      measurable:   json['measurable']   as String? ?? '',
      achievable:   json['achievable']   as String? ?? '',
      relevant:     json['relevant']     as String? ?? '',
      timeBound:    json['timeBound']    as String? ?? '',
      tip:          json['tip']          as String? ?? '',
      milestones:   parsedMilestones,
    );
  }
}
