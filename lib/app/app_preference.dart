import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/resources/language/language_manager.dart';

const String PREFS_KEY_LANG = "PREFS_KEY_LANG";
const String PREFS_KEY_ONBOARDING_SCREEN_VIEWED =
    "PREFS_KEY_ONBOARDING_SCREEN_VIEWED";
const String PREFS_KEY_IS_USER_LOGGED_IN = "PREFS_KEY_IS_USER_LOGGED_IN";

// Provider for SharedPreferences instance
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

// Provider for AppPreferences instance, depends on sharedPreferencesProvider
final appPreferencesProvider = Provider<AppPreferences>((ref) {
  // Ensure sharedPreferencesProvider has completed and has a value
  final sharedPrefs = ref.watch(sharedPreferencesProvider).requireValue;
  return AppPreferences(sharedPrefs);
});

class AppPreferences {
  final SharedPreferences _sharedPreferences;

  AppPreferences(this._sharedPreferences);

  // Get the stored app language code (e.g., 'en' or 'ar')
  String getAppLanguage() {
    String? language = _sharedPreferences.getString(PREFS_KEY_LANG);
    // Return the stored language or default to English
    return language ?? LanguageType.ENGLISH.getValue();
  }

  // Set (persist) the app language code in shared preferences
  Future<void> setAppLanguage(String langCode) async {
    await _sharedPreferences.setString(PREFS_KEY_LANG, langCode);
  }

  // Get the stored locale as a Flutter Locale object
  Future<Locale> getLocal() async {
    String currentLang = getAppLanguage(); // getAppLanguage is synchronous
    return currentLang == LanguageType.ARABIC.getValue()
        ? ARABIC_LOCAL
        : ENGLISH_LOCAL;
  }

  // --- Other preference methods (unchanged) ---
  Future<void> setOnBoardingScreenViewed() async {
    await _sharedPreferences.setBool(PREFS_KEY_ONBOARDING_SCREEN_VIEWED, true);
  }

  bool isOnBoardingScreenViewed() {
    return _sharedPreferences.getBool(PREFS_KEY_ONBOARDING_SCREEN_VIEWED) ?? false;
  }

  Future<void> setUserLoggedIn() async {
    await _sharedPreferences.setBool(PREFS_KEY_IS_USER_LOGGED_IN, true);
  }

  bool isUserLoggedIn() {
    return _sharedPreferences.getBool(PREFS_KEY_IS_USER_LOGGED_IN) ?? false;
  }

  Future<void> logout() async {
    await _sharedPreferences.remove(PREFS_KEY_IS_USER_LOGGED_IN);
  }
}
