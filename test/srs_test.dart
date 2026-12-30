import 'package:flutter_test/flutter_test.dart';
import 'package:skladuku/srs.dart';

void main() {
  const day = 24 * 60 * 60 * 1000;
  final now = DateTime(2026, 12, 30).millisecondsSinceEpoch;

  group('сходи інтервалів', () {
    test('сім щаблів із зростаючими паузами', () {
      expect(reviewGapsDays.length, 7);
      expect(reviewGapsDays.first, 0);
      expect(reviewGapsDays.last, 30);
      for (var i = 1; i < reviewGapsDays.length; i++) {
        expect(reviewGapsDays[i], greaterThan(reviewGapsDays[i - 1]));
      }
    });

    test('вірна відповідь піднімає на щабель, стеля — останній', () {
      expect(nextLevel(0, known: true), 1);
      expect(nextLevel(4, known: true), 5);
      expect(nextLevel(reviewGapsDays.length - 1, known: true),
          reviewGapsDays.length - 1);
    });

    test('промах відкидає на два кроки, але не нижче нуля', () {
      expect(nextLevel(0, known: false), 0);
      expect(nextLevel(2, known: false), 0);
      expect(nextLevel(3, known: false), 1);
      expect(nextLevel(6, known: false), 4);
    });

    test('наступний срок відповідає паузі щабля', () {
      expect(nextDueMs(0, now), now);
      expect(nextDueMs(1, now), now + day);
      expect(nextDueMs(6, now), now + 30 * day);
    });
  });

  group('черга повторень', () {
    test('кодування й читання стану', () {
      final state = {
        'кіт': const ReviewState(3, 111),
        'дім': const ReviewState(0, 222),
      };
      final back = decodeReview(encodeReview(state));
      expect(back.keys.toList()..sort(), ['дім', 'кіт']);
      expect(back['кіт']!.level, 3);
      expect(back['кіт']!.dueMs, 111);
    });

    test('битий код не кидає, а дає порожній стан', () {
      expect(decodeReview(null), isEmpty);
      expect(decodeReview(''), isEmpty);
      expect(decodeReview('не json'), isEmpty);
      expect(decodeReview('{"кіт": 7}'), isEmpty);
      expect(decodeReview('{"кіт": [9, 5]}')['кіт']!.level,
          reviewGapsDays.length - 1);
    });

    test('нові слова йдуть попереду прострочених', () {
      final state = {
        'старий': const ReviewState(2, now - 10 * day),
        'вчасний': const ReviewState(1, now - day),
      };
      final queue = pickDue(state, ['вчасний', 'новий', 'старий'], now);
      expect(queue.first, 'новий');
      expect(queue[1], 'старий');
      expect(queue[2], 'вчасний');
    });

    test('ще не чергове слово в чергу не потрапляє', () {
      final state = {'завтра': ReviewState(1, now + day)};
      expect(pickDue(state, ['завтра'], now), isEmpty);
      expect(countDue(state, ['завтра'], now), 0);
      expect(countDue(state, ['завтра', 'новеньке'], now), 1);
    });

    test('сеанс обмежений розміром', () {
      final pool = [for (var i = 0; i < 20; i++) 'слово$i'];
      expect(pickDue({}, pool, now).length, reviewSessionSize);
      expect(pickDue({}, pool, now, limit: 3).length, 3);
    });

    test('зрілі рахуються за порогом рівня', () {
      final state = {
        'а': const ReviewState(4, 0),
        'б': const ReviewState(6, 0),
        'в': const ReviewState(3, 0),
      };
      expect(countMature(state, 4), 2);
      expect(countMature(state, 6), 1);
      expect(countMature({}, 4), 0);
    });
  });
}
