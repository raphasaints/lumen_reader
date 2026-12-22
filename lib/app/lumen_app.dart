import 'package:flutter/material.dart';
import '../features/library/library_screen.dart';

class LumenApp extends StatelessWidget {
  const LumenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lumen Reader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B7CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF101016),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101016),
          centerTitle: false,
        ),
      ),
      home: const LibraryScreen(),
    );
  }
}
