import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawsilii/presentation/Notifications/firebase_notification.dart';
import 'package:tawsilii/presentation/resources/language_manager.dart';

import 'app/app.dart';
import 'app/app_preference.dart';
import 'firebase_options.dart';

// Provider for SharedPreferences

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences should be overridden');
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize essential services in parallel
    final results = await Future.wait([
      EasyLocalization.ensureInitialized(),
      SharedPreferences.getInstance(),
      Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    ]);

    final sharedPreferences = results[1] as SharedPreferences;
    final firebaseApp = results[2] as FirebaseApp;

    // Initialize notifications after Firebase is ready
    await FirebaseNotifications().initNotifications();

    runApp(
      EasyLocalization(
        supportedLocales: const [ARABIC_LOCAL, ENGLISH_LOCAL],
        path: ASSET_PATH_LOCALIZATIONS,
        fallbackLocale: ENGLISH_LOCAL,
        child: Phoenix(
          child: ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(sharedPreferences),
            ],
            child: const MyApp(),
          ),
        ),
      ),
    );
  } catch (e, stackTrace) {
    // Enhanced error handling
    debugPrint('Initialization error: $e');
    debugPrint('Stack trace: $stackTrace');

    // Fallback UI in case of initialization failure
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Initialization failed: ${e.toString()}'),
          ),
        ),
      ),
    );
  }
}