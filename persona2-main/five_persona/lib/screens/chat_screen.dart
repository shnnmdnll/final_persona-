import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../models/persona.dart';
import '../models/chat_session.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../services/gemini_service.dart';
import '../providers/chat_history_provider.dart';
import '../providers/language_provider.dart';

class ChatScreen extends StatefulWidget {
  final String personaLabel;
  final String personaName;
  final Persona persona;
  final String? sessionId;

  const ChatScreen({
    super.key,
    required this.personaLabel,
    required this.personaName,
    required this.persona,
    this.sessionId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();

  late final String _sessionId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // ✅ Stable session ID
    _sessionId = widget.sessionId ??
        DateTime.now().millisecondsSinceEpoch.toString();

    // ✅ Load existing messages (if any)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExistingSession();
    });
  }

  @override
  void dispose() {
    if (messages.isNotEmpty) {
      _autoSaveChat();
    }
    _textController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _loadExistingSession() {
    final chatProvider =
    Provider.of<ChatHistoryProvider>(context, listen: false);

    final session = chatProvider.sessions.firstWhere(
          (s) => s.id == _sessionId,
      orElse: () => ChatSession(
        id: _sessionId,
        personaName: widget.personaName,
        personaLabel: widget.personaLabel,
        messages: [],
        timestamp: DateTime.now(),
      ),
    );

    if (session.messages.isNotEmpty) {
      setState(() {
        messages.addAll(
          session.messages.map(
                (m) => ChatMessage(
              text: m['text'],
              role: m['role'],
            ),
          ),
        );
      });
      scrollToBottom();
    }
  }

  void addMessage(String text, String role) {
    setState(() {
      messages.add(ChatMessage(text: text, role: role));
    });
    scrollToBottom();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoSaveChat();
    });
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _autoSaveChat() async {
    final chatProvider =
    Provider.of<ChatHistoryProvider>(context, listen: false);

    final session = ChatSession(
      id: _sessionId,
      personaName: widget.personaName,
      personaLabel: widget.personaLabel,
      messages: messages
          .map((msg) => {
        'text': msg.text,
        'role': msg.role,
      })
          .toList(),
      timestamp: DateTime.now(),
    );

    await chatProvider.saveSession(session);
  }

  Future<void> handleSend() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    addMessage(text, "user");
    setState(() => _isLoading = true);

    try {
      final aiResponse = await GeminiService.sendMultiTurnMessage(
        conversationHistory: List.from(messages),
        persona: widget.persona,
      );
      addMessage(aiResponse, "model");
    } catch (e) {
      addMessage(
        '❌ Error: ${e.toString().split('\n').first}',
        "model",
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.personaName),
            Text(
              widget.personaLabel,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          if (messages.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'save') {
                  await _autoSaveChat();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                      Text(languageProvider.translate('save_success')),
                    ),
                  );
                } else if (value == 'clear') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Clear Chat'),
                      content: Text(
                          languageProvider.translate('clear_confirm')),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child:
                          Text(languageProvider.translate('cancel')),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.red),
                          child:
                          Text(languageProvider.translate('confirm')),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    setState(() {
                      messages.clear();
                    });
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'save',
                  child: Row(
                    children: [
                      const Icon(Icons.save, size: 20),
                      const SizedBox(width: 8),
                      Text(languageProvider.translate('save_chat')),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'clear',
                  child: Row(
                    children: [
                      const Icon(Icons.delete,
                          size: 20, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(
                        languageProvider.translate('clear_chat'),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chat,
                      size: 100,
                      color:
                      Theme.of(context).disabledColor),
                  const SizedBox(height: 16),
                  Text(languageProvider
                      .translate('start_chatting')),
                  Text(
                    languageProvider
                        .translate('multi_turn_context'),
                    style: TextStyle(
                      fontSize: 12,
                      color:
                      Theme.of(context).disabledColor,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              controller: scrollController,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                if (msg.role == 'system') {
                  return const SizedBox.shrink();
                }
                return MessageBubble(message: msg);
              },
            ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircularProgressIndicator(
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Text(languageProvider.translate('thinking')),
                ],
              ),
            ),
          InputBar(
            controller: _textController,
            onSendMessage: handleSend,
          ),
        ],
      ),
    );
  }
}
