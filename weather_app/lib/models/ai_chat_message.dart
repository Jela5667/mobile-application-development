enum ChatMessageType { user, ai }

class AIChatMessage {
  final String id;
  final String text;
  final ChatMessageType type;
  final DateTime timestamp;
  final Map<String, dynamic>? weatherContext;

  AIChatMessage({
    required this.id,
    required this.text,
    required this.type,
    required this.timestamp,
    this.weatherContext,
  });
}
