import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages the current locale and persists the user's language choice.
class LocaleProvider extends ChangeNotifier {
  static const String _localeKey = 'app_locale';

  Locale _locale;

  LocaleProvider(this._locale);

  Locale get locale => _locale;

  /// Initialize from SharedPreferences or fallback to device locale.
  static Future<LocaleProvider> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString(_localeKey);

    if (savedLocale != null) {
      return LocaleProvider(Locale(savedLocale));
    }

    // Default to device locale; fallback to English
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final langCode = ['ar', 'en'].contains(deviceLocale.languageCode)
        ? deviceLocale.languageCode
        : 'en';
    return LocaleProvider(Locale(langCode));
  }

  Future<void> setLocale(Locale newLocale) async {
    if (_locale == newLocale) return;
    _locale = newLocale;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, newLocale.languageCode);
  }

  void toggleLocale() {
    if (_locale.languageCode == 'ar') {
      setLocale(const Locale('en'));
    } else {
      setLocale(const Locale('ar'));
    }
  }
}
