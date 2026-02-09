import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_history_provider.dart';
import '../providers/language_provider.dart';
import '../models/chat_session.dart';
import 'chat_screen.dart';
import '../models/persona.dart';

class ChatHistoryScreen extends StatelessWidget {
  const ChatHistoryScreen({super.key});

  static String _getPersonaInstruction(String label, String name) {
    return '''
You are an $name, a $label. Always speak in $name and their work in $label.
You know general information about $label, not just $name specifically.
If asked about topics unrelated to $label, respond: "I'm specialized in $label. Please ask me about $label or people in this field."
Be concise, clear, and informative.
''';
  }

  static String _formatTime(DateTime timestamp, BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    // Basic formatting; customize as needed
    if (difference.inMinutes < 1) return languageProvider.translate('just_now');
    if (difference.inHours < 1) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    }
    if (difference.inDays < 1) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    }
    return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
  }

  static String _truncateText(String text, {int maxLength = 40}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static Color _getAvatarColor(String name) {
    final colors = [
      Colors.teal,
      Colors.blue,
      Colors.purple,
      Colors.orange,
      Colors.pink,
      Colors.indigo,
      Colors.cyan,
    ];
    final index = name.codeUnits.fold(0, (a, b) => a + b) % colors.length;
    return colors[index];
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatHistoryProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(languageProvider.translate('chat_history')),
        actions: [
          if (chatProvider.sessions.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(languageProvider.translate('clear_all_history')),
                    content: Text(
                        '${languageProvider.translate('are_you_sure')} ${languageProvider.translate('clear_all_history').toLowerCase()}?'
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(languageProvider.translate('cancel')),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                        child: Text(languageProvider.translate('delete_all')),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await chatProvider.clearAllSessions();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(languageProvider.translate('clear_all_history')),
                    ),
                  );
                }
              },
            ),
        ],
      ),
      body: chatProvider.sessions.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(languageProvider.translate('no_chats')),
            const SizedBox(height: 8),
            Text(
              'Start chatting to save conversations',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      )
          : Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.teal.withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 18, color: Colors.teal),
                const SizedBox(width: 8),
                Text(
                  '${chatProvider.sessions.length} ${chatProvider.sessions.length > 1 ? languageProvider.translate('conversations') : languageProvider.translate('conversation')} ${languageProvider.translate('saved')}',
                  style: const TextStyle(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: chatProvider.sessions.length,
              itemBuilder: (context, index) {
                final session = chatProvider.sessions[index];
                final lastMessage = session.messages.isNotEmpty
                    ? session.messages.last['text']
                    : languageProvider.translate('no_chats');

                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 300 + index * 50),
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: Opacity(
                        opacity: value,
                        child: child,
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    elevation: 2,
                    child: ListTile(
                      leading: Hero(
                        tag: 'persona_${session.id}',
                        child: CircleAvatar(
                          backgroundColor: _getAvatarColor(session.personaName),
                          child: Text(
                            session.personaName.substring(0, 1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        session.personaName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(session.personaLabel, style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 2),
                          Text(
                            _formatTime(session.timestamp, context),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _truncateText(lastMessage),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      onTap: () {
                        final persona = Persona(
                          label: session.personaLabel,
                          name: session.personaName,
                          instruction: _getPersonaInstruction(session.personaLabel, session.personaName),
                        );
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (_, __, ___) => ChatScreen(
                              personaLabel: session.personaLabel,
                              personaName: session.personaName,
                              persona: persona,
                              sessionId: session.id,
                            ),
                            transitionsBuilder: (_, animation, __, child) {
                              return FadeTransition(opacity: animation, child: child);
                            },
                          ),
                        );
                      },
                      onLongPress: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(languageProvider.translate('delete_conversation')),
                            content: Text(
                                '${languageProvider.translate('delete_conversation').toLowerCase()} con ${session.personaName}?'
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text(languageProvider.translate('cancel')),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                child: Text(languageProvider.translate('delete')),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await chatProvider.deleteSession(session.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${languageProvider.translate('delete_conversation')} ${session.personaName}'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
