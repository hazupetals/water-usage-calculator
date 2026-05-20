import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth_screen.dart';

void main() {
  runApp(WaterUsageApp());
}

class WaterUsageApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Water Usage Calculator Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: SplashRouter(), // First screen
    );
  }
}

// decide first screen
class SplashRouter extends StatelessWidget {
  Future<bool> checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("seenOnboarding") ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: checkOnboarding(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        bool seen = snapshot.data!;

        if (seen) {
          return AuthScreen();
        } else {
          return OnboardingScreen();
        }
      },
    );
  }
}