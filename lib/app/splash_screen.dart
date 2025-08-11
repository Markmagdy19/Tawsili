import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/app_preference.dart';
import '../presentation/Authentication/Login/login_page.dart'; // Ensure this path is correct for your project
import '../presentation/onBoarding/onBoarding_view.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  void _navigate(BuildContext context, AppPreferences appPreferences) {
    // Check if the onboarding screen has been viewed before
    if (appPreferences.isOnBoardingScreenViewed()) {
      log("Onboarding has been viewed, navigating to Login.");
      // Use pushReplacement to prevent the user from going back to the splash screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const SignInScreen()), // Ensure SignInScreen is correct
      );
    } else {
      log("Onboarding has NOT been viewed, navigating to Onboarding.");
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const OnBoardingView()),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to the provider's state changes for side-effects like navigation.
    ref.listen<AsyncValue<SharedPreferences>>(sharedPreferencesProvider, (previous, next) {
      next.when(
        data: (prefs) {
          // Once SharedPreferences is loaded, we can safely navigate.
          final appPreferences = AppPreferences(prefs);
          _navigate(context, appPreferences);
        },
        error: (error, stackTrace) {
          // If loading fails, it's safest to assume it's a first run.
          log("Error loading SharedPreferences: $error. Navigating to Onboarding as a fallback.");
          // Navigate to onboarding as a safe fallback.
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const OnBoardingView()),
          );
        },
        // While loading, we do nothing and just show the UI below.
        loading: () {},
      );
    });

    // This is the UI that will be displayed while waiting for preferences to load.
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image(
          image: AssetImage('assets/images/png/Logo.png'),
          width: 200,
          height: 200,
        ),
      ),
    );
  }
}