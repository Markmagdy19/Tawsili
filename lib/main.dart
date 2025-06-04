import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawsilii/presentation/Notifications/firebase_notification.dart';
import 'package:tawsilii/presentation/live_tracking/location_manager.dart';
import 'package:tawsilii/presentation/resources/language/language_manager.dart';
import 'app/app.dart';
import 'firebase_options.dart';

// Provider for SharedPreferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences should be overridden');
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase services first
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    await Firebase.initializeApp();
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug, // or AndroidProvider.playIntegrity
      appleProvider: AppleProvider.debug, // or AppleProvider.appAttest
    );



    // Initialize App Check
    // await FirebaseAppCheck.instance.activate(
    //   webProvider: ReCaptchaV3Provider('recaptcha-v3-site-key'),
    //   androidProvider: AndroidProvider.debug,
    //   appleProvider: AppleProvider.debug,
    // );

    // Initialize other services in parallel
    final (prefs, _) = await (
    SharedPreferences.getInstance(),
    EasyLocalization.ensureInitialized(),
    ).wait;

    // Initialize notifications
    await FirebaseNotifications().initNotifications();
    LocationManager.shared.initLocation();

    runApp(
      EasyLocalization(
        supportedLocales: const [ARABIC_LOCAL, ENGLISH_LOCAL],
        path: ASSET_PATH_LOCALIZATIONS,
        fallbackLocale: ENGLISH_LOCAL,
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MyApp(),
        ),
      ),
    );
  } catch (e, stackTrace) {
    // Enhanced error handling and fallback UI
    debugPrint('Initialization error: $e\n$stackTrace');
    _runFallbackApp(e);
  }
}

void _runFallbackApp(Object error) {
  runApp(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 50, color: Colors.red),
                const SizedBox(height: 20),
                Text(
                  'Initialization Error'.tr(),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => main(),
                  child: Text('Retry'.tr()),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}