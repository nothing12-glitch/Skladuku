import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._(this._p);
  final SharedPreferences _p;

  static Future<AppSettings> load() async =>
      AppSettings._(await SharedPreferences.getInstance());

  bool get upperCase => _p.getBool('upperCase') ?? false;
  set upperCase(bool v) { _p.setBool('upperCase', v); notifyListeners(); }

  double get speechRate => _p.getDouble('speechRate') ?? 0.45;
  set speechRate(double v) { _p.setDouble('speechRate', v); notifyListeners(); }

  ThemeMode get themeMode => ThemeMode.values[_p.getInt('themeMode') ?? 0];
  set themeMode(ThemeMode v) { _p.setInt('themeMode', v.index); notifyListeners(); }

  int get wordsRead => _p.getInt('wordsRead') ?? 0;
  void addWordRead() { _p.setInt('wordsRead', wordsRead + 1); notifyListeners(); }
  void resetProgress() { _p.setInt('wordsRead', 0); notifyListeners(); }

  int getLevelStars(int levelId) => _p.getInt('level_$levelId') ?? 0;
  void setLevelStars(int levelId, int stars) {
    _p.setInt('level_$levelId', stars);
    notifyListeners();
  }

  int get totalStars {
    var total = 0;
    for (final loc in locations) {
      for (final lv in loc.levels) {
        total += getLevelStars(lv.id);
      }
    }
    return total;
  }
}
