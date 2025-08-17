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
// Modified MyApp widget
class MyApp extends ConsumerStatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  // We'll set the initial route directly to the splash screen
  final String _initialRoute = Routes.splashRoute;

  @override
  void initState() {
    super.initState();
  }

  // The _initializeApp method is no longer needed
  // Future<void> _initializeApp() async {
  //   log('1. _initializeApp started.');
  //
  //
  //
  //     final authService = ref.read(authServiceProvider);
  //     log('2. AuthService instance obtained. Starting token validation...');
  //
  //     final bool isTokenValid = await authService.validateTokenApi();
  //     log('3. Token validation complete. isTokenValid: $isTokenValid');
  //
  //     final appPreferences = ref.read(appPreferencesProvider);
  //     final bool onBoardingViewed = appPreferences.isOnBoardingScreenViewed();
  //     log('4. isOnBoardingScreenViewed: $onBoardingViewed');
  //
  //   //   if (isTokenValid) {
  //   //     _initialRoute = Routes.HomeRoute;
  //   //   } else {
  //   //     if (onBoardingViewed) {
  //   //       _initialRoute = Routes.loginRoute;
  //   //     } else {
  //   //       _initialRoute = Routes.onBoardingRoute;
  //   //     }
  //   //   }
  //   // } catch (e) {
  //   //
  //   //   log('ERROR: [MyApp] Failed to initialize and determine route: $e');
  //   //
  //   //   _initialRoute = Routes.loginRoute;
  //   // } finally {
  //   //   // Once the route is determined, mark as initialized and rebuild.
  //   //   if (mounted) {
  //   //     setState(() {
  //   //       _isInitialized = true;
  //   //       log('5. Initialization complete. Setting initialRoute to $_initialRoute');
  //   //     });
  //   //   }
  //   // }
  // }

  @override
  Widget build(BuildContext context) {
    // The splash screen is now the entry point, and it handles its own navigation.
    log('MyApp build called with initialRoute: $_initialRoute');
    return MaterialApp(
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      debugShowCheckedModeBanner: false,
      onGenerateRoute: RouteGenerator.getRoute,
      initialRoute: _initialRoute,
      theme: getApplicationTheme(),
    );
  }
}