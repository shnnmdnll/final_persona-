// lib/models/chat_session.dart
class ChatSession {
  final String id;
  final String personaName;
  final String personaLabel;
  final List<Map<String, dynamic>> messages;
  final DateTime timestamp;

  ChatSession({
    required this.id,
    required this.personaName,
    required this.personaLabel,
    required this.messages,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'personaName': personaName,
    'personaLabel': personaLabel,
    'messages': messages,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
    id: json['id'],
    personaName: json['personaName'],
    personaLabel: json['personaLabel'],
    messages: List<Map<String, dynamic>>.from(json['messages']),
    timestamp: DateTime.parse(json['timestamp']),
  );
}