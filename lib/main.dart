import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/prompt_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Prompt Generator',
      theme: ThemeData(
        useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF0F1020),
  // Ensure ColorScheme brightness matches ThemeData.brightness to avoid assertion failures
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      home: const PromptScreen(),
    );
  }
}
