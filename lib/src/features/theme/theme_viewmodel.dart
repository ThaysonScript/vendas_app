import 'package:flutter/material.dart';

/// Mantém a preferência de tema em memória durante a execução.
///
/// O aplicativo inicia no modo claro e, ao alternar, notifica todos os
/// widgets que observam este estado.
class ThemeViewModel extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void setThemeMode(ThemeMode themeMode) {
    if (_themeMode == themeMode) return;
    _themeMode = themeMode;
    notifyListeners();
  }

  void setDarkMode(bool isDarkMode) {
    setThemeMode(isDarkMode ? ThemeMode.dark : ThemeMode.light);
  }

  void toggleTheme() {
    setDarkMode(!isDarkMode);
  }
}
