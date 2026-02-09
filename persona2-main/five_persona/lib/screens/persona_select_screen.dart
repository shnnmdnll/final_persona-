import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'chat_screen.dart';
import 'chat_history_screen.dart';
import '../models/persona.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../providers/chat_history_provider.dart';

class PersonaSelectScreen extends StatelessWidget {
  const PersonaSelectScreen({super.key});

  static String getPersonaInstruction(String label, String name) {
    return '''
You are an $name, a $label. Always speak in $name and their work in $label. 
You know general information about $label, not just $name specifically. 
If asked about topics unrelated to $label, respond: "I'm specialized in $label. Please ask me about $label or people in this field." 
Be concise, clear, and informative.
''';
  }

  String _getLanguageName(String code, LanguageProvider languageProvider) {
    switch (code) {
      case 'en':
        return languageProvider.translate('english');
      case 'es':
        return languageProvider.translate('spanish');
      case 'fr':
        return languageProvider.translate('french');
      case 'de':
        return languageProvider.translate('german');
      case 'ja':
        return languageProvider.translate('japanese');
      default:
        return 'English';
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final chatProvider = Provider.of<ChatHistoryProvider>(context);

    final personas = [
      {
        'label': 'MUSIC ARTIST',
        'name': 'Taylor Swift',
        'icon': Icons.music_note,
        'color': Colors.pink
      },
      {
        'label': 'LAWYER',
        'name': 'Risa Hontiveros',
        'icon': Icons.gavel,
        'color': Colors.blue
      },
      {
        'label': 'CHEF',
        'name': 'Jorge Mendez',
        'icon': Icons.restaurant_menu,
        'color': Colors.orange
      },
      {
        'label': 'MAYOR',
        'name': 'Vico Sotto',
        'icon': Icons.account_balance,
        'color': Colors.green
      },
      {
        'label': 'PSYCHIATRIST',
        'name': 'Carl Jung',
        'icon': Icons.psychology,
        'color': Colors.purple
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(languageProvider.translate('select_persona')),
        backgroundColor:
        themeProvider.isDarkMode ? Colors.grey[850] : Colors.teal[600],
        actions: [
          // Theme switcher
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: themeProvider.isDarkMode
                ? languageProvider.translate('light_mode')
                : languageProvider.translate('dark_mode'),
          ),
          // Language switcher dropdown
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (languageCode) {
              languageProvider.changeLanguage(languageCode);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'en',
                child: Row(
                  children: [
                    Text('🇺🇸'),
                    const SizedBox(width: 12),
                    Text(_getLanguageName('en', languageProvider)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'es',
                child: Row(
                  children: [
                    Text('🇪🇸'),
                    const SizedBox(width: 12),
                    Text(_getLanguageName('es', languageProvider)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'fr',
                child: Row(
                  children: [
                    Text('🇫🇷'),
                    const SizedBox(width: 12),
                    Text(_getLanguageName('fr', languageProvider)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'de',
                child: Row(
                  children: [
                    Text('🇩🇪'),
                    const SizedBox(width: 12),
                    Text(_getLanguageName('de', languageProvider)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'ja',
                child: Row(
                  children: [
                    Text('🇯🇵'),
                    const SizedBox(width: 12),
                    Text(_getLanguageName('ja', languageProvider)),
                  ],
                ),
              ),
            ],
          ),
          // Chat history button with badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.history),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ChatHistoryScreen()),
                  );
                },
                tooltip: languageProvider.translate('chat_history'),
              ),
              if (chatProvider.sessions.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      chatProvider.sessions.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Recent chats preview
          if (chatProvider.sessions.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.teal.withOpacity(0.1),
              child: Row(
                children: [
                  Icon(Icons.history, size: 16, color: Colors.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${chatProvider.sessions.length} ${chatProvider.sessions.length > 1 ? languageProvider.translate('conversations') : languageProvider.translate('conversation')} ${languageProvider.translate('saved')}',
                      style: const TextStyle(color: Colors.teal, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ChatHistoryScreen()),
                      );
                    },
                    child: Text(
                      '${languageProvider.translate('view_all')} →',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: personas.length,
              itemBuilder: (context, index) {
                final data = personas[index];
                final persona = Persona(
                  label: data['label'] as String,
                  name: data['name'] as String,
                  instruction: getPersonaInstruction(
                    data['label'] as String,
                    data['name'] as String,
                  ),
                );

                // Check if there are existing chats for this persona
                final existingChats = chatProvider.sessions
                    .where((session) => session.personaName == persona.name)
                    .length;

                return Card(
                  margin:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: 2,
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (data['color'] as Color).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        data['icon'] as IconData,
                        color: data['color'] as Color,
                      ),
                    ),
                    title: Text(
                      persona.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(persona.label),
                        if (existingChats > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(Icons.chat, size: 12, color: Colors.green),
                                const SizedBox(width: 4),
                                Text(
                                  '$existingChats ${languageProvider.translate('saved')} ${existingChats > 1 ? languageProvider.translate('conversations') : languageProvider.translate('conversation')}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            personaLabel: persona.label,
                            personaName: persona.name,
                            persona: persona,
                          ),
                        ),
                      );
                    },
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
