import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/forum_repository.dart';
import '../data/models.dart';

class Session extends ChangeNotifier {
  Session(this.repository, {this.member, this.preview = false, this.locale});
  final ForumRepository repository;
  final bool preview;
  Member? member;
  ThemeMode themeMode = ThemeMode.system;
  Locale? locale;

  Future<void> setLocale(Locale value) async {
    locale = value;
    notifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('ui_locale', value.languageCode);
    } catch (_) {
      // Keep the selected language for this session if storage is unavailable.
    }
  }

  void authenticated(Member value) {
    member = value;
    notifyListeners();
  }

  void setTheme(ThemeMode value) {
    themeMode = value;
    notifyListeners();
  }

  Future<void> logout() async {
    await repository.logout();
    member = null;
    notifyListeners();
  }
}
