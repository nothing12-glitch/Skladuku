import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'alphabet_data.dart';
import 'data.dart';
import 'math_data.dart';
import 'profiles.dart';

/// Ключі, які належать усій сім'ї, а не одній дитині.
const _globalKeys = {
  'upperCase',
  'speechRate',
  'themeMode',
  'dailyGoal',
  'ttsMuted',
  'ttsRate',
  'ttsPitch',
  'ttsVoiceName',
  'profiles',
  'activeProfile',
  'seenVersion',
};

const _activityKey = 'activityLog';

/// Варіанти щоденної мети читання.
const dailyGoalOptions = [5, 10, 15, 20, 30, 50];

String _dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class DayActivity {
  const DayActivity(this.day, this.words, this.texts, this.games, this.stars);
  final String day;
  final int words;
  final int texts;
  final int games;
  final int stars;

  int get total => words + texts * 3 + games + stars;
}

class AppSettings extends ChangeNotifier {
  AppSettings._(this._p, this._profile);

  final SharedPreferences _p;
  String _profile;

  static Future<AppSettings> load() async {
    final p = await SharedPreferences.getInstance();
    await _migrate(p);
    final active = p.getString('activeProfile') ?? '1';
    return AppSettings._(p, active);
  }

  /// Створює перший профіль і переносить старий прогрес без префікса під нього.
  static Future<void> _migrate(SharedPreferences p) async {
    if (decodeProfiles(p.getString('profiles')).isEmpty) {
      await p.setString('profiles',
          encodeProfiles([ChildProfile(id: '1', name: 'Маля', emoji: '🧒', createdMs: DateTime.now().millisecondsSinceEpoch)]));
      await p.setString('activeProfile', '1');
    }
    for (final key in p.getKeys().toList()) {
      if (key.contains('.') || _globalKeys.contains(key)) continue;
      final value = p.get(key);
      if (value is int) {
        await p.setInt('1.$key', value);
      } else if (value is double) {
        await p.setDouble('1.$key', value);
      } else if (value is bool) {
        await p.setBool('1.$key', value);
      } else if (value is String) {
        await p.setString('1.$key', value);
      } else if (value is List<String>) {
        await p.setStringList('1.$key', value);
      } else {
        continue;
      }
      await p.remove(key);
    }
  }

  String _k(String key) => _globalKeys.contains(key) ? key : '$_profile.$key';

  /// Тимчасово читає/пише під іншим профілем.
  T _as<T>(String profileId, T Function() body) {
    final prev = _profile;
    _profile = profileId;
    try {
      return body();
    } finally {
      _profile = prev;
    }
  }

  // === Профілі ===
  List<ChildProfile> get profiles => decodeProfiles(_p.getString('profiles'));
  String get activeProfileId => _profile;
  int get profileCount => profiles.length;

  ChildProfile get activeProfile => profiles.firstWhere(
        (f) => f.id == _profile,
        orElse: () => profiles.isEmpty
            ? const ChildProfile(id: '1', name: 'Маля', emoji: '🧒', createdMs: 0)
            : profiles.first,
      );

  bool get hasChildren => profiles.length > 1;

  Future<void> switchProfile(String id) async {
    if (id == _profile) return;
    _profile = id;
    await _p.setString('activeProfile', id);
    notifyListeners();
  }

  Future<void> addProfile(String name, String emoji) async {
    final list = List<ChildProfile>.from(profiles);
    var highest = 0;
    for (final f in list) {
      final n = int.tryParse(f.id) ?? 0;
      if (n > highest) highest = n;
    }
    final nextId = '${highest + 1}';
    list.add(ChildProfile(
        id: nextId,
        name: name.trim().isEmpty ? 'Дитина $nextId' : name.trim(),
        emoji: emoji,
        createdMs: DateTime.now().millisecondsSinceEpoch));
    await _p.setString('profiles', encodeProfiles(list));
    notifyListeners();
  }

  Future<void> updateProfile(String id, {String? name, String? emoji}) async {
    final list = profiles.map((f) {
      if (f.id != id) return f;
      return ChildProfile(
        id: f.id,
        name: (name != null && name.trim().isNotEmpty) ? name.trim() : f.name,
        emoji: (emoji != null && emoji.isNotEmpty) ? emoji : f.emoji,
        createdMs: f.createdMs,
      );
    }).toList();
    await _p.setString('profiles', encodeProfiles(list));
    notifyListeners();
  }

  /// Видаляє профіль разом з його прогресом. Останній профіль не чіпаємо.
  Future<void> deleteProfile(String id) async {
    if (profiles.length <= 1) return;
    final list = profiles.where((f) => f.id != id).toList();
    for (final key in _p.getKeys().toList()) {
      if (key.startsWith('$id.')) await _p.remove(key);
    }
    await _p.setString('profiles', encodeProfiles(list));
    if (_profile == id) {
      _profile = list.first.id;
      await _p.setString('activeProfile', _profile);
    }
    notifyListeners();
  }

  int starsOf(String profileId) => _as(profileId, () => totalStars);
  int textsReadOf(String profileId) => _as(profileId, () => textsRead);
  int streakOf(String profileId) => _as(profileId, () => streakDays);

  int get familyStars =>
      profiles.fold(0, (n, f) => n + _as(f.id, () => totalStars));

  // === Налаштування ===
  bool get upperCase => _p.getBool(_k('upperCase')) ?? false;
  set upperCase(bool v) {
    _p.setBool(_k('upperCase'), v);
    notifyListeners();
  }

  double get speechRate => _p.getDouble(_k('speechRate')) ?? 0.45;
  set speechRate(double v) {
    _p.setDouble(_k('speechRate'), v);
    notifyListeners();
  }

  ThemeMode get themeMode => ThemeMode.values[_p.getInt(_k('themeMode')) ?? 0];
  set themeMode(ThemeMode v) {
    _p.setInt(_k('themeMode'), v.index);
    notifyListeners();
  }

  /// Скільки слів дитина має прочитати на день.
  int get dailyGoal => _p.getInt(_k('dailyGoal')) ?? 10;

  set dailyGoal(int v) {
    _p.setInt(_k('dailyGoal'), v);
    notifyListeners();
  }

  bool get goalReached => wordsToday >= dailyGoal;

  int get wordsToday => today.words;
  int get textsToday => today.texts;
  DayActivity get today => activityFor(DateTime.now());

  DayActivity activityFor(DateTime day) {
    final m = _activity[_dayKey(day)] ?? const <String, int>{};
    return DayActivity(
      _dayKey(day),
      m['w'] ?? 0,
      m['t'] ?? 0,
      m['g'] ?? 0,
      m['s'] ?? 0,
    );
  }

  Map<String, Map<String, int>> get _activity {
    final raw = _p.getString(_k(_activityKey));
    if (raw == null || raw.isEmpty) return {};
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final out = <String, Map<String, int>>{};
      m.forEach((date, values) {
        if (values is! Map) return;
        out[date] = values.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      });
      return out;
    } catch (_) {
      return {};
    }
  }

  /// Днів активності за останній [days]-денний проміжок (включно з сьогодні).
  List<DayActivity> series([int days = 7]) {
    final now = DateTime.now();
    return [
      for (var i = days - 1; i >= 0; i--)
        activityFor(now.subtract(Duration(days: i))),
    ];
  }

  int get activeDays => _activity.length;

  int get weeklyWords => series(7).fold(0, (n, d) => n + d.words);
  int get weeklyTexts => series(7).fold(0, (n, d) => n + d.texts);
  int get weeklyActiveDays => series(7).where((d) => d.total > 0).length;

  void _bumpDay(Map<String, Map<String, int>> log, String date, String field, int delta) {
    if (delta == 0) return;
    final day = Map<String, int>.from(log[date] ?? const <String, int>{});
    day[field] = (day[field] ?? 0) + delta;
    log[date] = day;
  }

  void _saveActivity(Map<String, Map<String, int>> log) {
    final keys = log.keys.toList()..sort();
    while (keys.length > 180) {
      log.remove(keys.removeAt(0));
    }
    _p.setString(_k(_activityKey), jsonEncode(log));
  }

  void addActivity({int words = 0, int texts = 0, int games = 0, int stars = 0}) {
    final log = _activity;
    final d = _dayKey(DateTime.now());
    _bumpDay(log, d, 'w', words);
    _bumpDay(log, d, 't', texts);
    _bumpDay(log, d, 'g', games);
    _bumpDay(log, d, 's', stars);
    _saveActivity(log);
    notifyListeners();
  }

  // === Прогрес читання ===
  int get wordsRead => _p.getInt(_k('wordsRead')) ?? 0;
  void addWordRead() {
    _p.setInt(_k('wordsRead'), wordsRead + 1);
    addActivity(words: 1);
    notifyListeners();
  }

  void resetProgress() {
    _p.setInt(_k('wordsRead'), 0);
    notifyListeners();
  }

  // === Рівні ===
  int getLevelStars(int levelId) => _p.getInt(_k('level_$levelId')) ?? 0;
  void setLevelStars(int levelId, int stars) {
    final gained = stars - getLevelStars(levelId);
    _p.setInt(_k('level_$levelId'), stars);
    if (gained > 0) addActivity(stars: gained);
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

  // === Ігри ===
  int get gamesPlayed => _p.getInt(_k('gamesPlayed')) ?? 0;
  void addGamePlayed() {
    _p.setInt(_k('gamesPlayed'), gamesPlayed + 1);
    addActivity(games: 1);
    notifyListeners();
  }

  int get perfectRounds => _p.getInt(_k('perfectRounds')) ?? 0;
  void addPerfectRound() {
    _p.setInt(_k('perfectRounds'), perfectRounds + 1);
    notifyListeners();
  }

  int get memoryWins => _p.getInt(_k('memoryWins')) ?? 0;
  void addMemoryWin() {
    _p.setInt(_k('memoryWins'), memoryWins + 1);
    notifyListeners();
  }

  int get memorySmartWins => _p.getInt(_k('memorySmartWins')) ?? 0;
  void addMemorySmartWin() {
    _p.setInt(_k('memorySmartWins'), memorySmartWins + 1);
    notifyListeners();
  }

  int get syllablesHeard => _p.getInt(_k('syllablesHeard')) ?? 0;
  void addSyllablesHeard(int n) {
    _p.setInt(_k('syllablesHeard'), syllablesHeard + n);
    notifyListeners();
  }

  // === Досягнення ===
  List<String> get seenAchievements =>
      _p.getStringList(_k('seenAchievements')) ?? const [];
  void markAchievementsSeen(Iterable<String> ids) {
    _p.setStringList(
        _k('seenAchievements'), {...seenAchievements, ...ids}.toList());
    notifyListeners();
  }

  int get freshAchievementCount => _p.getInt(_k('freshAchievements')) ?? 0;

  /// Скільки відзнак ще не показано на іконці нагород.
  void setFreshAchievements(int n) {
    if (freshAchievementCount == n) return;
    _p.setInt(_k('freshAchievements'), n);
    notifyListeners();
  }

  // === Азбука ===
  Set<String> get _learnedLetters =>
      (_p.getStringList(_k('learnedLetters')) ?? const []).toSet();
  int get lettersLearned => _learnedLetters.length;
  bool isLetterLearned(String letter) => _learnedLetters.contains(letter);
  void markLetterLearned(String letter) {
    if (isLetterLearned(letter)) return;
    final s = _learnedLetters..add(letter);
    _p.setStringList(_k('learnedLetters'), s.toList());
    notifyListeners();
  }

  // === Лічба ===
  Set<int> get _learnedNumbers =>
      (_p.getStringList(_k('learnedNumbers')) ?? const [])
          .map(int.parse)
          .toSet();
  int get numbersLearned => _learnedNumbers.length;
  bool isNumberLearned(int digit) => _learnedNumbers.contains(digit);
  void markNumberLearned(int digit) {
    final s = _learnedNumbers..add(digit);
    _p.setStringList(_k('learnedNumbers'), s.map((e) => '$e').toList());
    notifyListeners();
  }

  int get countingWins => _p.getInt(_k('countingWins')) ?? 0;
  void addCountingWin() {
    _p.setInt(_k('countingWins'), countingWins + 1);
    notifyListeners();
  }

  int get additionWins => _p.getInt(_k('additionWins')) ?? 0;
  void addAdditionWin() {
    _p.setInt(_k('additionWins'), additionWins + 1);
    notifyListeners();
  }

  // === Казки ===
  Set<String> get _readStories =>
      (_p.getStringList(_k('readStories')) ?? const []).toSet();
  int get storiesRead => _readStories.length;
  bool isStoryRead(String id) => _readStories.contains(id);
  void markStoryRead(String id) {
    final s = _readStories..add(id);
    _p.setStringList(_k('readStories'), s.toList());
    notifyListeners();
  }

  // === Бібліотека (відвідані розділи) ===
  Set<String> get _libraryVisits =>
      (_p.getStringList(_k('librarySections')) ?? const []).toSet();
  int get librarySectionsVisited => _libraryVisits.length;
  bool isLibrarySectionVisited(String id) => _libraryVisits.contains(id);
  void markLibrarySection(String id) {
    if (_libraryVisits.contains(id)) return;
    final s = _libraryVisits..add(id);
    _p.setStringList(_k('librarySections'), s.toList());
    notifyListeners();
  }

  // === Читалка ===
  Set<String> get _readTexts =>
      (_p.getStringList(_k('readTexts')) ?? const []).toSet();
  int get textsRead => _readTexts.length;
  bool isTextRead(String id) => _readTexts.contains(id);
  void markTextRead(String id) {
    if (_readTexts.contains(id)) return;
    final s = _readTexts..add(id);
    _p.setStringList(_k('readTexts'), s.toList());
    addActivity(texts: 1);
    notifyListeners();
  }

  double get wpmBest {
    final v = _p.getDouble(_k('wpmBest'));
    return v ?? 0;
  }

  void submitWpm(double v) {
    if (v <= wpmBest) return;
    _p.setDouble(_k('wpmBest'), v);
    notifyListeners();
  }

  // === Набори слів ===
  Set<String> get _knownPackWords =>
      (_p.getStringList(_k('knownWords')) ?? const []).toSet();
  int get wordsKnown => _knownPackWords.length;
  bool isWordKnown(String word) => _knownPackWords.contains(word);
  void markWordKnown(String word) {
    if (isWordKnown(word)) return;
    final s = _knownPackWords..add(word);
    _p.setStringList(_k('knownWords'), s.toList());
    addActivity(words: 1);
    notifyListeners();
  }

  int packWordsDone(Iterable<String> words) =>
      words.where(isWordKnown).length;

  // === Для батьків ===
  int get totalLevels => locations.fold(0, (n, l) => n + l.levels.length);

  int locationStars(Location location) =>
      location.levels.fold(0, (n, lv) => n + getLevelStars(lv.id));

  int get locationStarsMax =>
      locations.fold(0, (n, l) => n + l.levels.length * 3);

  /// Літери Азбуки, які дитина ще не відкрила.
  List<String> get lettersToPractice => ukrainianAlphabet
      .map((l) => l.char)
      .where((c) => !isLetterLearned(c))
      .toList();

  /// Цифри Лічби, які дитина ще не відкрила.
  List<String> get numbersToPractice => mathNumbers
      .map((n) => '${n.digit}')
      .where((d) => !isNumberLearned(int.parse(d)))
      .toList();

  /// Локації мапи пригод, де ще є непочаті рівні.
  List<Location> get locationsToPractice => locations
      .where((l) => l.levels.any((lv) => getLevelStars(lv.id) == 0))
      .toList();

  /// Скидає прогрес поточної дитини, зберігаючи налаштування сім'ї.
  Future<void> resetAll() async {
    for (final key in _p.getKeys().toList()) {
      if (key.startsWith('$_profile.')) await _p.remove(key);
    }
    notifyListeners();
  }

  // === Резервна копія ===
  /// base64-код усього прогресу всіх дітей — щоб перенести на інший пристрій.
  String exportCode() {
    final data = <String, Object>{};
    for (final key in _p.getKeys()) {
      if (_globalKeys.contains(key)) continue;
      final value = _p.get(key);
      if (value == null) continue;
      data[key] = value;
    }
    return base64Url.encode(utf8.encode(jsonEncode({
      'app': 'skladuku',
      'v': 1,
      'profiles': _p.getString('profiles'),
      'data': data,
    })));
  }

  /// Повертає кількість відновлених записів; 0 — якщо код недійсний.
  Future<int> importCode(String code) async {
    final trimmed = code.replaceAll(RegExp(r'\s+'), '');
    if (trimmed.isEmpty) return 0;
    Map<String, dynamic> raw;
    try {
      raw = jsonDecode(utf8.decode(base64Url.decode(trimmed))) as Map<String, dynamic>;
    } catch (_) {
      return 0;
    }
    final data = raw['data'] is Map
        ? (raw['data'] as Map).cast<String, dynamic>()
        : raw;
    final profiles = raw['profiles'];
    if (profiles is String && decodeProfiles(profiles).isNotEmpty) {
      await _p.setString('profiles', profiles);
    }
    var restored = 0;
    for (final entry in data.entries) {
      if (_globalKeys.contains(entry.key) || !entry.key.contains('.')) continue;
      final v = entry.value;
      if (v is int) {
        await _p.setInt(entry.key, v);
      } else if (v is double) {
        await _p.setDouble(entry.key, v);
      } else if (v is num) {
        await _p.setInt(entry.key, v.toInt());
      } else if (v is bool) {
        await _p.setBool(entry.key, v);
      } else if (v is String) {
        await _p.setString(entry.key, v);
      } else if (v is List) {
        await _p.setStringList(entry.key, v.map((e) => '$e').toList());
      } else {
        continue;
      }
      restored++;
    }
    if (restored > 0 && profiles is String && decodeProfiles(profiles).isNotEmpty) {
      final ids = decodeProfiles(profiles).map((f) => f.id).toSet();
      if (!ids.contains(_profile)) {
        _profile = ids.first;
        await _p.setString('activeProfile', _profile);
      }
    }
    notifyListeners();
    return restored;
  }

  // === «Що нового» ===
  String get seenVersion => _p.getString(_k('seenVersion')) ?? '';
  set seenVersion(String v) {
    _p.setString(_k('seenVersion'), v);
    notifyListeners();
  }

  // === 🔥 Щоденний streak ===
  int get streakDays => _p.getInt(_k('streakDays')) ?? 0;

  DateTime get lastPlayDate {
    final ms = _p.getInt(_k('lastPlayDate')) ?? 0;
    return ms == 0 ? DateTime(2000) : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Викликається при кожному запуску застосунку.
  /// Оновлює лічильник серії днів поспіль.
  void updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = lastPlayDate;
    final lastDay = DateTime(last.year, last.month, last.day);

    if (lastDay == today) return; // вже оновлено сьогодні

    final diff = today.difference(lastDay).inDays;
    if (diff == 1) {
      // наступний день поспіль — збільшуємо серію
      _p.setInt(_k('streakDays'), streakDays + 1);
    } else if (diff > 1) {
      // серія перервана — починаємо з 1
      _p.setInt(_k('streakDays'), 1);
    } else {
      // перший запуск взагалі
      _p.setInt(_k('streakDays'), 1);
    }
    _p.setInt(_k('lastPlayDate'), now.millisecondsSinceEpoch);
    notifyListeners();
  }

  /// Бонусний множник за серію.
  /// 3 дні = ×2, 7 днів = ×3, 14 днів = ×4, 30 днів = ×5
  int get streakBonus {
    if (streakDays >= 30) return 4;
    if (streakDays >= 14) return 3;
    if (streakDays >= 7) return 2;
    if (streakDays >= 3) return 1;
    return 0;
  }
}
