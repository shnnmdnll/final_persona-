import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';

class ChatStorage {
  static Future<void> saveMessages(
      String sessionId,
      List<ChatMessage> messages,
      ) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList =
    messages.map((m) => jsonEncode(m.toJson())).toList();
    await prefs.setStringList('chat_messages_$sessionId', jsonList);
  }

  static Future<List<ChatMessage>> loadMessages(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList =
        prefs.getStringList('chat_messages_$sessionId') ?? [];

    return jsonList
        .map((j) => ChatMessage.fromJson(jsonDecode(j)))
        .toList();
  }
}

