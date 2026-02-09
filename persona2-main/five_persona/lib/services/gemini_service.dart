import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/persona.dart';

class GeminiService {
  static const String apiKey = 'AIzaSyD5UxRc5QWnqYx0MeRh8O1r6z0LzERP5xI';
  static const String apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  // 🔥 Format messages for Gemini
  static List<Map<String, dynamic>> _formatMessages(List<ChatMessage> messages) {
    return messages.map((msg) {
      return {
        'role': msg.role, // "user" or "model"
        'parts': [
          {'text': msg.text}
        ],
      };
    }).toList();
  }

  // 🔥 Send multi-turn conversation to Gemini with a persona
  static Future<String> sendMultiTurnMessage({
    required List<ChatMessage> conversationHistory,
    required Persona persona,
  }) async {
    try {
      final body = {
        'contents': _formatMessages(conversationHistory),
        'system_instruction': {
          'parts': [
            {'text': persona.instruction} // ← Persona instruction (3rd person)
          ]
        },
        'generationConfig': {
          'temperature': 0.7,
          'topK': 1,
          'topP': 1,
          'maxOutputTokens': 2250,
        }
      };

      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']['message'] ?? 'Unknown error';
        return 'Error: ${response.statusCode} - $errorMessage';
      }
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}