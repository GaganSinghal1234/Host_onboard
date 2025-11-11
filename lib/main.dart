import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/experience_selection_screen.dart';

void main() {
  runApp(const ProviderScope(child: HotspotOnboardApp()));
}

class HotspotOnboardApp extends StatelessWidget {
  const HotspotOnboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotspot Onboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF141218),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2B2630),
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1B171B),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      home: const ExperienceSelectionScreen(),
    );
  }
}
