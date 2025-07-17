import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tawsilii/presentation/resources/language/language_manager.dart';
import '../presentation/resources/language/language_notifier.dart';
import '../presentation/resources/routes_manager.dart';
import '../presentation/resources/themes_manager.dart';
import 'app_preference.dart'; // Ensure this import is correct

class MyApp extends ConsumerStatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  // Initialize to a default that will be immediately overwritten
  // once _initializeLocaleAndRoute completes.
  String _initialRoute = Routes.onBoardingRoute; // Default to onboarding until determined

  @override
  void initState() {
    super.initState();
    print('DEBUG: [MyApp] initState called, attempting to initialize locale and determine initial route.'); //
    _initializeLocaleAndRoute(); //
  }

  Future<void> _initializeLocaleAndRoute() async {
    try {
      final appPreferences = ref.read(appPreferencesProvider); //
      print('DEBUG: [MyApp] AppPreferences instance obtained.'); //

      // Initialize locale
      final locale = await appPreferences.getLocal(); //
      if (mounted) { //
        print('DEBUG: [MyApp] Initial locale from prefs: ${locale.languageCode}, setting via notifier.'); //
        ref.read(localeProvider.notifier).setLocale(context, locale); //
      }

      // Determine initial route based on onboarding status
      final bool onBoardingViewed = appPreferences.isOnBoardingScreenViewed(); //
      final bool userLoggedIn = appPreferences.isUserLoggedIn(); //

      if (onBoardingViewed && userLoggedIn) { //
        _initialRoute = Routes.mainRoute; // Assuming a main route after login
        print('DEBUG: [MyApp] Onboarding viewed and user logged in, setting initial route to Main.'); //
      } else if (onBoardingViewed && !userLoggedIn) { //
        _initialRoute = Routes.loginRoute; //
        print('DEBUG: [MyApp] Onboarding viewed but user not logged in, setting initial route to Login.'); //
      } else { //
        _initialRoute = Routes.onBoardingRoute; //
        print('DEBUG: [MyApp] Onboarding not viewed, setting initial route to OnBoarding.'); //
      }

      setState(() {}); // Rebuild to apply the new initial route

    } catch (e) {
      debugPrint('ERROR: [MyApp] Failed to initialize locale or determine route: $e'); //
      if (mounted) { //
        print('DEBUG: [MyApp] Falling back to default English locale and Onboarding route.'); //
        ref.read(localeProvider.notifier).setLocale(context, ENGLISH_LOCAL); //
        _initialRoute = Routes.onBoardingRoute; //
        setState(() {}); //
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('DEBUG: [MyApp] build called.'); //
    final currentLocaleFromProvider = ref.watch(localeProvider); //
    print('DEBUG: [MyApp] Current locale from localeProvider: ${currentLocaleFromProvider.languageCode}'); //

    return Builder(
      builder: (context) {
        final easyLocalizationLocale = context.locale; //
        print('DEBUG: [MyApp.Builder] Current EasyLocalization context locale: ${easyLocalizationLocale.languageCode}'); //

        return MaterialApp(
          localizationsDelegates: context.localizationDelegates, //
          supportedLocales: context.supportedLocales, //
          locale: easyLocalizationLocale, //
          debugShowCheckedModeBanner: false, //
          onGenerateRoute: RouteGenerator.getRoute, //
          initialRoute: _initialRoute, // Use the dynamically determined initial route
          theme: getApplicationTheme(), //
        );
      },
    );
  }
}