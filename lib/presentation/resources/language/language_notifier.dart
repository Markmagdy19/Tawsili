// language_notifier.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_preference.dart';
import 'language_manager.dart';

// Define a StateNotifier to manage the current locale
class LocaleNotifier extends StateNotifier<Locale> {
  final AppPreferences _appPreferences;

  // Constructor now only takes AppPreferences. Initial locale will be set from MyApp.
  LocaleNotifier(this._appPreferences) : super(ENGLISH_LOCAL) { // Use ENGLISH_LOCAL constant
    print('DEBUG: [LocaleNotifier] Initialized with default state: ${state.languageCode}'); // Debug print
  }

  // Method to update the locale. It takes BuildContext to interact with EasyLocalization.
  Future<void> setLocale(BuildContext context, Locale newLocale) async {
    print('DEBUG: [LocaleNotifier] setLocale called with newLocale: ${newLocale.languageCode}'); // Debug print

    // Update the Riverpod state
    state = newLocale;
    print('DEBUG: [LocaleNotifier] Riverpod state updated to: ${state.languageCode}'); // Debug print

    // Persist the new locale
    await _appPreferences.setAppLanguage(newLocale.languageCode); // This already has prints

    // Update EasyLocalization's locale
    await context.setLocale(newLocale); // This is the EasyLocalization method
    print('DEBUG: [LocaleNotifier] EasyLocalization context locale is now: ${context.locale.languageCode}'); // Debug print

    // Verify consistency after setting
    if (state.languageCode != context.locale.languageCode) {
      print('WARNING: [LocaleNotifier] Riverpod state and EasyLocalization context locale are out of sync!');
    }
  }
}

// Create a StateNotifierProvider for the LocaleNotifier.
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  // Watch appPreferencesProvider to get the AppPreferences instance.
  final appPreferences = ref.watch(appPreferencesProvider);
  return LocaleNotifier(appPreferences);
});