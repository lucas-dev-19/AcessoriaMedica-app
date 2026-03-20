import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  bool darkMode = false;
  Locale locale = const Locale('pt', 'BR');
  String treatment = 'Dr.';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    darkMode = prefs.getBool('pref_dark_mode') ?? false;

    final lang = prefs.getString('pref_language') ?? 'pt-BR';
    locale = _localeFromString(lang);

    treatment = prefs.getString('pref_treatment') ?? 'Dr.';

    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pref_dark_mode', value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    locale = _localeFromString(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pref_language', value);
    notifyListeners();
  }

  Future<void> setTreatment(String value) async {
    treatment = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pref_treatment', value);
    notifyListeners();
  }

  Locale _localeFromString(String value) {
    switch (value) {
      case 'en':
        return const Locale('en');
      case 'es':
        return const Locale('es');
      case 'pt-BR':
      default:
        return const Locale('pt', 'BR');
    }
  }

  String languageCode() {
    if (locale.languageCode == 'pt') return 'pt';
    return locale.languageCode;
  }
}
