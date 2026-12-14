import 'package:flutter/material.dart';

class AppNotifier extends ChangeNotifier {
  static final AppNotifier instance = AppNotifier._();
  AppNotifier._();

  bool _isDark = true;
  bool get isDark => _isDark;

  String _language = 'العربية';
  String get language => _language;
  bool get isArabic => _language == 'العربية';

  TextDirection get textDirection => isArabic ? TextDirection.rtl : TextDirection.ltr;
  Locale get locale => isArabic ? const Locale('ar') : const Locale('en');

  void setDarkMode(bool val) {
    if (_isDark != val) {
      _isDark = val;
      notifyListeners();
    }
  }

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }

  void setLanguage(String lang) {
    if (_language != lang) {
      _language = lang;
      notifyListeners();
    }
  }

  int _progressUpdateTick = 0;
  int get progressUpdateTick => _progressUpdateTick;

  void notifyProgressChanged() {
    _progressUpdateTick++;
    notifyListeners();
  }

  void notifyUserChanged() {
    notifyListeners();
  }
}
