import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_preference.dart';

// Define a StateNotifier to manage the current locale
class LocaleNotifier extends StateNotifier<Locale> {
  final AppPreferences _appPreferences;

  // Constructor now only takes AppPreferences. Initial locale will be set from MyApp.
  LocaleNotifier(this._appPreferences) : super(const Locale('en')); // Default to English initially

  // Method to update the locale. It takes BuildContext to interact with EasyLocalization.
  Future<void> setLocale(BuildContext context, Locale newLocale) async {
    state = newLocale; // Update the Riverpod state
    await _appPreferences.setAppLanguage(newLocale.languageCode); // Persist the new locale
    await context.setLocale(newLocale); // Update EasyLocalization's locale
  }
}

// Create a StateNotifierProvider for the LocaleNotifier.
// This provider will be initialized with the AppPreferences instance.
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  // Watch appPreferencesProvider to get the AppPreferences instance.
  final appPreferences = ref.watch(appPreferencesProvider);
  return LocaleNotifier(appPreferences);
});