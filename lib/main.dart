import 'package:flutter/material.dart';
import 'screens/ai_assistant_screen.dart';

void main() {
  runApp(const GuruAIApp());
}

class GuruAIApp extends StatelessWidget {
  const GuruAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GuruAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A3A8F),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF0F2FA),
      ),
      home: const AiAssistantScreen(),
    );
  }
}
