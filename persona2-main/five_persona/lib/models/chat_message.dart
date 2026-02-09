class ChatMessage {
  final String text;
  final String role;

  ChatMessage({
    required this.text,
    required this.role,
  });

  // ✅ Convert ChatMessage → Map
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'role': role,
    };
  }

  // ✅ Convert Map → ChatMessage
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      text: json['text'] as String,
      role: json['role'] as String,
    );
  }
}
