import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/app_preference.dart'; // Import app_preference
import '../presentation/Authentication/Login/login_page.dart';
import '../presentation/onBoarding/onBoarding_view.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startDelay();
  }

  void _startDelay() {
    _timer = Timer(const Duration(seconds: 4), _navigate);
  }

  void _navigate() {
    // We use context.mounted to ensure the widget is still in the tree
    if (!mounted) return;

    try {
      // Access the AppPreferences instance using Riverpod's ref
      final appPreferences = ref.read(appPreferencesProvider);

      if (appPreferences.isOnBoardingScreenViewed()) {
        log("the onboarding is viewed");

        Navigator.of(context).pushReplacement(

          MaterialPageRoute(builder: (context) => const SignInScreen()),
        );
      } else {
        // Otherwise, go to the onboarding screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const OnBoardingView()), // Assuming you have an OnboardingScreen widget
        );
      }
    } catch (e) {
      // Handle the case where SharedPreferences is not ready yet.
      // This can happen if the splash screen is very short.
      // A simple retry or navigating to a default page are options.
      // For robustness, we'll default to the login screen in case of an error.
      print("Error reading app preferences: $e");
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const SignInScreen()),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image(
          image: AssetImage('assets/images/png/Logo.png'),
          width: 200, // Adjust the size as needed
          height: 200, // Adjust the size as needed
        ),
      ),
    );
  }
}