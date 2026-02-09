import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// -----------------------------
/// Persona color model
/// -----------------------------
class PersonaColors {
  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color onPrimary;
  final Color onSecondary;
  final Color onBackground;
  final Color onSurface;

  const PersonaColors({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.onPrimary,
    required this.onSecondary,
    required this.onBackground,
    required this.onSurface,
  });
}

/// -----------------------------
/// Theme Provider
/// -----------------------------
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  String _persona = 'friendly';

  ThemeMode get themeMode => _themeMode;
  String get persona => _persona;

  /// -----------------------------
  /// Persona palettes
  /// -----------------------------
  static const Map<String, PersonaColors> _personaLight = {
    'friendly': PersonaColors(
      primary: Color(0xFF6A1B9A),
      secondary: Color(0xFFD500F9),
      background: Color(0xFFF3E5F5),
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onBackground: Colors.black,
      onSurface: Colors.black,
    ),
    'professional': PersonaColors(
      primary: Color(0xFF1565C0),
      secondary: Color(0xFF42A5F5),
      background: Color(0xFFF5F7FA),
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onBackground: Colors.black,
      onSurface: Colors.black,
    ),
  };

  static const Map<String, PersonaColors> _personaDark = {
    'friendly': PersonaColors(
      primary: Color(0xFFCE93D8),
      secondary: Color(0xFFEA80FC),
      background: Color(0xFF121212),
      surface: Color(0xFF1E1E1E),
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onBackground: Colors.white,
      onSurface: Colors.white,
    ),
    'professional': PersonaColors(
      primary: Color(0xFF90CAF9),
      secondary: Color(0xFF64B5F6),
      background: Color(0xFF0F172A),
      surface: Color(0xFF1E293B),
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onBackground: Colors.white,
      onSurface: Colors.white,
    ),
  };

  /// -----------------------------
  /// Base theme (shared styles)
  /// -----------------------------
  static final ThemeData _baseTheme = ThemeData(
    fontFamily: GoogleFonts.lato().fontFamily,
    cardTheme: CardThemeData(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
  );

  /// -----------------------------
  /// Build theme dynamically
  /// -----------------------------
  ThemeData _buildTheme(Brightness brightness) {
    final colors = brightness == Brightness.dark
        ? _personaDark[_persona]!
        : _personaLight[_persona]!;

    return _baseTheme.copyWith(
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      primaryColor: colors.primary,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        secondary: colors.secondary,
        background: colors.background,
        surface: colors.surface,
        error: Colors.red,
        onPrimary: colors.onPrimary,
        onSecondary: colors.onSecondary,
        onBackground: colors.onBackground,
        onSurface: colors.onSurface,
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 0,
      ),
    );
  }

  /// -----------------------------
  /// Current theme getter
  /// -----------------------------
  ThemeData get currentTheme {
    final brightness = _themeMode == ThemeMode.system
        ? WidgetsBinding.instance.platformDispatcher.platformBrightness
        : (_themeMode == ThemeMode.dark
        ? Brightness.dark
        : Brightness.light);

    return _buildTheme(brightness);
  }

  /// -----------------------------
  /// Actions
  /// -----------------------------
  void setTheme(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode =
    _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setPersona(String persona) {
    _persona = persona;
    notifyListeners();
  }

  bool get isDarkMode {
    if (_themeMode == ThemeMode.system) {
      final brightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      return brightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }
}
