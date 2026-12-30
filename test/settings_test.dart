import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skladuku/settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('старий прогрес переїжджає під перший профіль', () async {
    SharedPreferences.setMockInitialValues({
      'streakDays': 5,
      'wordsRead': 12,
      'seenAchievements': <String>['first_word'],
      'level_1': 3,
      'speechRate': 0.3,
    });

    final s = await AppSettings.load();
    final p = await SharedPreferences.getInstance();

    expect(p.getKeys(), contains('1.streakDays'));
    expect(p.getKeys(), isNot(contains('streakDays')));
    expect(p.getKeys(), isNot(contains('1.speechRate')),
        reason: 'глобальні налаштування лишаються без префікса');
    expect(s.streakDays, 5);
    expect(s.wordsRead, 12);
    expect(s.seenAchievements, ['first_word']);
    expect(s.getLevelStars(1), 3);
    expect(s.speechRate, 0.3);
    expect(s.profiles.length, 1);
    expect(s.activeProfile.name, 'Маля');
  });

  test('прогрес дітей ізольований, налаштування спільні', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await AppSettings.load();

    s.setLevelStars(1, 3);
    s.markStoryRead('kolobok');
    s.markTextRead('kit_slon');
    s.dailyGoal = 20;

    await s.addProfile('Софійка', '👧');
    final sophia = s.profiles.last;
    expect(s.profileCount, 2);

    await s.switchProfile(sophia.id);
    expect(s.totalStars, 0);
    expect(s.storiesRead, 0);
    expect(s.textsRead, 0);
    expect(s.dailyGoal, 20, reason: 'мета одна на сім’ю');

    await s.switchProfile('1');
    expect(s.storiesRead, 1);
    expect(s.textsRead, 1);
    expect(s.dailyGoal, 20);
    expect(s.starsOf(sophia.id), 0);
    expect(s.starsOf('1'), s.totalStars);
    expect(s.familyStars, s.totalStars);
  });

  test('resetAll чіпає лише поточну дитину', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await AppSettings.load();
    s.markStoryRead('kolobok');
    await s.addProfile('Хлопчик', '👦');
    final second = s.profiles.last.id;
    await s.switchProfile(second);
    s.markStoryRead('mavka');

    await s.resetAll();
    expect(s.storiesRead, 0);
    await s.switchProfile('1');
    expect(s.storiesRead, 1, reason: 'перша дитина не постраждала');
  });

  test('видалення профілю забирає його ключі', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await AppSettings.load();
    await s.addProfile('Тимофій', '👦');
    final id = s.profiles.last.id;
    await s.switchProfile(id);
    s.markLetterLearned('А');
    expect(s.lettersLearned, 1);

    await s.switchProfile('1');
    await s.deleteProfile(id);
    final p = await SharedPreferences.getInstance();
    expect(p.getKeys().any((k) => k.startsWith('$id.')), isFalse);
    expect(s.profileCount, 1);
    expect(s.activeProfileId, '1');
  });

  test('щоденна мета рахує слова та тексти один раз', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await AppSettings.load();
    expect(s.dailyGoal, 10);

    s.markWordKnown('кіт');
    s.markWordKnown('кіт');
    expect(s.wordsToday, 1);
    expect(s.wordsKnown, 1);

    s.markTextRead('kit_slon');
    s.markTextRead('kit_slon');
    expect(s.textsToday, 1);
    expect(s.textsRead, 1);

    s.dailyGoal = 1;
    expect(s.goalReached, isTrue);
    expect(s.weeklyWords, 1);
    expect(s.weeklyTexts, 1);
    expect(s.weeklyActiveDays, 1);
    expect(s.series(7).length, 7);
  });

  test('код резервної копії відновлює прогрес', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await AppSettings.load();
    first.setLevelStars(2, 3);
    first.markStoryRead('ripka');
    first.markTextRead('kit_slon');
    first.markWordKnown('хліб');
    first.submitWpm(42.5);
    await first.addProfile('Софійка', '👧');
    final code = first.exportCode();
    expect(code, isNotEmpty);

    SharedPreferences.setMockInitialValues({});
    final second = await AppSettings.load();
    expect(second.totalStars, 0);
    expect(second.profileCount, 1);

    final restored = await second.importCode(code);
    expect(restored, greaterThan(4));
    expect(second.profileCount, 2);
    expect(second.getLevelStars(2), 3);
    expect(second.storiesRead, 1);
    expect(second.textsRead, 1);
    expect(second.wordsKnown, 1);
    expect(second.wpmBest, closeTo(42.5, 0.01));
    expect(second.starsOf(first.activeProfileId), first.totalStars);
  });

  test('сміттєвий код не псує прогрес', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await AppSettings.load();
    s.markStoryRead('kolobok');

    expect(await s.importCode('не код зовсім'), 0);
    expect(await s.importCode(''), 0);
    expect(await s.importCode('########'), 0);
    expect(s.storiesRead, 1);
  });

  test('лічильник свіжих відзнак накопичується й скидається', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await AppSettings.load();
    expect(s.freshAchievementCount, 0);
    s.setFreshAchievements(3);
    expect(s.freshAchievementCount, 3);
    s.setFreshAchievements(0);
    expect(s.freshAchievementCount, 0);
  });

  test('seenVersion спільний для всієї сім’ї', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await AppSettings.load();
    expect(s.seenVersion, isEmpty);
    s.seenVersion = '9.9.9';
    await s.addProfile('Друга', '👧');
    await s.switchProfile(s.profiles.last.id);
    expect(s.seenVersion, '9.9.9');
  });
}
