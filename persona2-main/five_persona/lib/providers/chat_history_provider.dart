import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_session.dart';

class ChatHistoryProvider with ChangeNotifier {
  List<ChatSession> _sessions = [];
  bool _autoSave = true; // ADD THIS

  List<ChatSession> get sessions => _sessions;
  bool get autoSave => _autoSave; // ADD THIS

  ChatHistoryProvider() {
    _loadSessions();
    _loadAutoSaveSetting(); // ADD THIS
  }

  Future<void> _loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getStringList('chat_sessions') ?? [];

    _sessions = sessionsJson
        .map((json) => ChatSession.fromJson(jsonDecode(json)))
        .toList()
        .reversed
        .toList();

    notifyListeners();
  }

  // ADD THIS METHOD
  Future<void> _loadAutoSaveSetting() async {
    final prefs = await SharedPreferences.getInstance();
    _autoSave = prefs.getBool('auto_save') ?? true;
  }

  // ADD THIS METHOD
  Future<void> toggleAutoSave(bool value) async {
    _autoSave = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_save', value);
    notifyListeners();
  }

  Future<void> saveSession(ChatSession session) async {
    // Only save if auto-save is enabled
    if (!_autoSave) return;

    // Check if session already exists
    final existingIndex = _sessions.indexWhere((s) => s.id == session.id);

    if (existingIndex != -1) {
      // Update existing session
      _sessions[existingIndex] = session;
    } else {
      // Add new session
      _sessions.insert(0, session);
      // Keep only last 20 sessions
      if (_sessions.length > 20) {
        _sessions = _sessions.sublist(0, 20);
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = _sessions.reversed
        .map((s) => jsonEncode(s.toJson()))
        .toList();

    await prefs.setStringList('chat_sessions', sessionsJson);
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    _sessions.removeWhere((session) => session.id == id);

    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = _sessions.reversed
        .map((s) => jsonEncode(s.toJson()))
        .toList();

    await prefs.setStringList('chat_sessions', sessionsJson);
    notifyListeners();
  }

  Future<void> clearAllSessions() async {
    _sessions.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('chat_sessions');
    notifyListeners();
  }
}