import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._(this._p);
  final SharedPreferences _p;

  static Future<AppSettings> load() async =>
      AppSettings._(await SharedPreferences.getInstance());

  bool get upperCase => _p.getBool('upperCase') ?? false;
  set upperCase(bool v) {
    _p.setBool('upperCase', v);
    notifyListeners();
  }

  double get speechRate => _p.getDouble('speechRate') ?? 0.45;
  set speechRate(double v) {
    _p.setDouble('speechRate', v);
    notifyListeners();
  }

  ThemeMode get themeMode => ThemeMode.values[_p.getInt('themeMode') ?? 0];
  set themeMode(ThemeMode v) {
    _p.setInt('themeMode', v.index);
    notifyListeners();
  }

  int get wordsRead => _p.getInt('wordsRead') ?? 0;
  void addWordRead() {
    _p.setInt('wordsRead', wordsRead + 1);
    notifyListeners();
  }

  void resetProgress() {
    _p.setInt('wordsRead', 0);
    notifyListeners();
  }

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

  int get levelsDone {
    var n = 0;
    for (final loc in locations) {
      for (final lv in loc.levels) {
        if (getLevelStars(lv.id) > 0) n++;
      }
    }
    return n;
  }

  int get gamesPlayed => _p.getInt('gamesPlayed') ?? 0;
  void addGamePlayed() {
    _p.setInt('gamesPlayed', gamesPlayed + 1);
    notifyListeners();
  }

  int get perfectRounds => _p.getInt('perfectRounds') ?? 0;
  void addPerfectRound() {
    _p.setInt('perfectRounds', perfectRounds + 1);
    notifyListeners();
  }

  int get memoryWins => _p.getInt('memoryWins') ?? 0;
  void addMemoryWin() {
    _p.setInt('memoryWins', memoryWins + 1);
    notifyListeners();
  }

  int get memorySmartWins => _p.getInt('memorySmartWins') ?? 0;
  void addMemorySmartWin() {
    _p.setInt('memorySmartWins', memorySmartWins + 1);
    notifyListeners();
  }

  int get syllablesHeard => _p.getInt('syllablesHeard') ?? 0;
  void addSyllablesHeard(int n) {
    _p.setInt('syllablesHeard', syllablesHeard + n);
    notifyListeners();
  }

  List<String> get seenAchievements =>
      _p.getStringList('seenAchievements') ?? const [];
  void markAchievementsSeen(Iterable<String> ids) {
    _p.setStringList(
        'seenAchievements', {...seenAchievements, ...ids}.toList());
    notifyListeners();
  }

  Set<String> get _learnedLetters =>
      (_p.getStringList('learnedLetters') ?? const []).toSet();
  int get lettersLearned => _learnedLetters.length;
  bool isLetterLearned(String letter) => _learnedLetters.contains(letter);
  void markLetterLearned(String letter) {
    final s = _learnedLetters..add(letter);
    _p.setStringList('learnedLetters', s.toList());
    notifyListeners();
  }

  Set<int> get _learnedNumbers =>
      (_p.getStringList('learnedNumbers') ?? const [])
          .map(int.parse)
          .toSet();
  int get numbersLearned => _learnedNumbers.length;
  bool isNumberLearned(int digit) => _learnedNumbers.contains(digit);
  void markNumberLearned(int digit) {
    final s = _learnedNumbers..add(digit);
    _p.setStringList('learnedNumbers', s.map((e) => '$e').toList());
    notifyListeners();
  }

  int get countingWins => _p.getInt('countingWins') ?? 0;
  void addCountingWin() {
    _p.setInt('countingWins', countingWins + 1);
    notifyListeners();
  }

  int get additionWins => _p.getInt('additionWins') ?? 0;
  void addAdditionWin() {
    _p.setInt('additionWins', additionWins + 1);
    notifyListeners();
  }

  Set<String> get _readStories =>
      (_p.getStringList('readStories') ?? const []).toSet();
  int get storiesRead => _readStories.length;
  bool isStoryRead(String id) => _readStories.contains(id);
  void markStoryRead(String id) {
    final s = _readStories..add(id);
    _p.setStringList('readStories', s.toList());
    notifyListeners();
  }
}
