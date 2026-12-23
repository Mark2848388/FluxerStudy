import 'package:flutter/material.dart';
import '../screens/app_shell.dart';

class FluxerApp extends StatefulWidget {
  const FluxerApp({super.key});
  @override
  State<FluxerApp> createState() => _FluxerAppState();
}

class _FluxerAppState extends State<FluxerApp> {
  ThemeMode _themeMode = ThemeMode.system;
  void toggleTheme() => setState(() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  });

  ThemeData _buildTheme(Brightness brightness) {
    const seed = Color(0xFF9B8CFF);
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness).copyWith(
      surface: dark ? const Color(0xFF111117) : const Color(0xFFFAFAFD),
      surfaceContainer: dark ? const Color(0xFF181820) : const Color(0xFFF0EFF6),
      surfaceContainerHighest: dark ? const Color(0xFF22222C) : const Color(0xFFE9E7F1),
      primary: dark ? const Color(0xFFB6A8FF) : const Color(0xFF6554D9),
      secondary: dark ? const Color(0xFF8F83C8) : const Color(0xFF6256A8),
    );
    return ThemeData(
      colorScheme: scheme,
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: dark ? const Color(0xFF0B0B10) : const Color(0xFFFAFAFD),
      canvasColor: dark ? const Color(0xFF111117) : const Color(0xFFFAFAFD),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: dark ? const Color(0xFF17171F) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: dark ? const Color(0xFF292833) : const Color(0xFFECEAF2))),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? const Color(0xFF0B0B10) : const Color(0xFFFAFAFD),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF1A1A23) : const Color(0xFFF0EFF6),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: scheme.primary, width: 1.3)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FluxerStudy',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: AppShell(onToggleTheme: toggleTheme),
    );
  }
}
