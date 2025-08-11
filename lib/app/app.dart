// app.dart
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tawsilii/app/splash_screen.dart';
import '../presentation/Authentication/Login/auth_service-login.dart';
import '../presentation/resources/routes_manager.dart';
import '../presentation/resources/themes_manager.dart';
import 'app_preference.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  // Set a default loading/splash route.
  // This route will be used while async initialization is in progress.
  String _initialRoute = Routes.splashRoute;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    log('1. _initializeApp started.');
    try {
      final authService = ref.read(authServiceProvider);
      log('2. AuthService instance obtained. Starting token validation...');

      // Validate the token from secure storage
      final bool isTokenValid = await authService.validateTokenApi(); //
      log('3. Token validation complete. isTokenValid: $isTokenValid');

      // Determine the initial route based on token validity
      if (isTokenValid) {
        _initialRoute = Routes.HomeRoute; // Assuming HomeRoute is defined in your routes_manager
        log('4. Token is valid. Setting initial route to Home.');
      } else {
        // If the token is not valid, check if onboarding has been viewed
        final appPreferences = ref.read(appPreferencesProvider);
        final bool onBoardingViewed = appPreferences.isOnBoardingScreenViewed(); //
        log('4a. isOnBoardingScreenViewed: $onBoardingViewed');

        if (onBoardingViewed) {
          _initialRoute = Routes.loginRoute;
          log('4b. Token is invalid, but onboarding viewed. Setting initial route to Login.');
        } else {
          _initialRoute = Routes.onBoardingRoute;
          log('4b. Token is invalid, and onboarding not viewed. Setting initial route to OnBoarding.');
        }
      }

      // Rebuild the widget with the correct initial route
      if (mounted) {
        log('5. Calling setState to rebuild with new initialRoute: $_initialRoute');
        setState(() {});
      }
    } catch (e) {
      log('ERROR: [MyApp] Failed to initialize and determine route: $e');
      if (mounted) {
        // Fallback to a safe route in case of an error
        _initialRoute = Routes.loginRoute;
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    log('6. MyApp build called with initialRoute: $_initialRoute');

    // Return the MaterialApp with the determined initial route
    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      debugShowCheckedModeBanner: false,
      // Define a custom builder to show the splash screen while initializing
      builder: (context, child) {
        if (_initialRoute == Routes.splashRoute) {
          return const SplashScreen(); // Show your splash screen widget
        }
        return child!;
      },
      onGenerateRoute: RouteGenerator.getRoute,
      initialRoute: _initialRoute,
      theme: getApplicationTheme(),
    );
  }
}