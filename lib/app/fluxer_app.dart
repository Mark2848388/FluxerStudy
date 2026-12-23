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

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF7667E8);
    return MaterialApp(
      title: 'FluxerStudy',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF7F7FB), cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero)),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark), useMaterial3: true, cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero)),
      home: AppShell(onToggleTheme: toggleTheme),
    );
  }
}
