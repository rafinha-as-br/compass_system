import 'package:flutter/material.dart';

import 'landing_page.dart';

void main() => runApp(const CompassLandingApp());

class CompassLandingApp extends StatelessWidget {
  const CompassLandingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Compass System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4B0082)),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LandingPage(),
    );
  }
}
