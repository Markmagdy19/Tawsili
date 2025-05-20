import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../presentation/resources/language_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String PREFS_KEY_LANG = "PREFS_KEY_LANG";
const String PREFS_KEY_ONBOARDING_SCREEN_VIEWED =
    "PREFS_KEY_ONBOARDING_SCREEN_VIEWED";
const String PREFS_KEY_IS_USER_LOGGED_IN = "PREFS_KEY_IS_USER_LOGGED_IN";

// 1. Create a provider that initializes SharedPreferences
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

// 2. Create a provider that depends on the initialized SharedPreferences
final appPreferencesProvider = Provider<AppPreferences>((ref) {
  // Use .requireValue to ensure SharedPreferences is loaded
  final sharedPrefs = ref.watch(sharedPreferencesProvider).requireValue;
  return AppPreferences(sharedPrefs);
});

class AppPreferences {
  final SharedPreferences _sharedPreferences;

  AppPreferences(this._sharedPreferences);

  String getAppLanguage() {
    String? language = _sharedPreferences.getString(PREFS_KEY_LANG);
    return language ?? LanguageType.ENGLISH.getValue();
  }

  Future<void> changeAppLanguage() async {
    String currentLang = getAppLanguage();
    if (currentLang == LanguageType.ARABIC.getValue()) {
      await _sharedPreferences.setString(
          PREFS_KEY_LANG, LanguageType.ENGLISH.getValue());
    } else {
      await _sharedPreferences.setString(
          PREFS_KEY_LANG, LanguageType.ARABIC.getValue());
    }
  }

  Locale getLocal() {
    String currentLang = getAppLanguage();
    return currentLang == LanguageType.ARABIC.getValue()
        ? ARABIC_LOCAL
        : ENGLISH_LOCAL;
  }

  // on boarding
  Future<void> setOnBoardingScreenViewed() async {
    await _sharedPreferences.setBool(PREFS_KEY_ONBOARDING_SCREEN_VIEWED, true);
  }

  bool isOnBoardingScreenViewed() {
    return _sharedPreferences.getBool(PREFS_KEY_ONBOARDING_SCREEN_VIEWED) ?? false;
  }

  // login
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