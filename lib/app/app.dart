import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawsilii/presentation/resources/language/language_manager.dart';
import '../presentation/resources/language/language_notifier.dart';
import '../presentation/resources/routes_manager.dart';
import '../presentation/resources/themes_manager.dart';
import 'app_preference.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    print('DEBUG: [MyApp] initState called, attempting to initialize locale.');
    _initializeLocale();
  }

  Future<void> _initializeLocale() async {
    try {
      final appPreferences = ref.read(appPreferencesProvider);
      print('DEBUG: [MyApp] AppPreferences instance obtained, getting initial locale from prefs.');
      final locale = await appPreferences.getLocal();
      if (mounted) {
        print('DEBUG: [MyApp] Initial locale from prefs: ${locale.languageCode}, setting via notifier.');

        ref.read(localeProvider.notifier).setLocale(context, locale);
      }
    } catch (e) {
      debugPrint('ERROR: [MyApp] Failed to initialize locale: $e');
      if (mounted) {
        print('DEBUG: [MyApp] Falling back to default English locale.');
        // Fallback using the root context
        ref.read(localeProvider.notifier).setLocale(context, ENGLISH_LOCAL);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('DEBUG: [MyApp] build called.');
    final currentLocaleFromProvider = ref.watch(localeProvider);
    print('DEBUG: [MyApp] Current locale from localeProvider: ${currentLocaleFromProvider.languageCode}');

    return Builder(
      builder: (context) {

        final easyLocalizationLocale = context.locale;
        print('DEBUG: [MyApp.Builder] Current EasyLocalization context locale: ${easyLocalizationLocale.languageCode}');

        return MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: easyLocalizationLocale,
          debugShowCheckedModeBanner: false,
          onGenerateRoute: RouteGenerator.getRoute,
          initialRoute: Routes.onBoardingRoute,
          theme: getApplicationTheme(),
        );
      },
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: const [ENGLISH_LOCAL, ARABIC_LOCAL],
      path: ASSET_PATH_LOCALIZATIONS,
      fallbackLocale: ENGLISH_LOCAL,
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWith((ref) => sharedPreferences),
        ],
        child: const MyApp(),
      ),
    ),
  );
}