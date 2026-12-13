import 'package:flutter_test/flutter_test.dart';
import 'package:solara/core/services/srs_service.dart';
import 'package:solara/data/models/personal_word.dart';
import 'package:solara/data/models/word_entry.dart';

void main() {
  const srs = SrsService();
  final baseDate = DateTime(2026, 6, 1);

  PersonalWord makeCard({
    int reps = 0,
    int interval = 1,
    double ef = 2.5,
  }) {
    return PersonalWord(
      word: const WordEntry(
        id: 'a1_0001',
        seqOrder: 1,
        spanish: 'hola',
        pos: 'interjection',
        cefr: 'A1',
        phonetic: '/ˈo.la/',
        english: 'hello',
        arabic: 'مرحباً',
        exampleEs: '¡Hola! ¿Cómo estás?',
        exampleEn: 'Hello! How are you?',
        exampleAr: 'مرحباً! كيف حالك؟',
        isFalseFriend: false,
      ),
      unlockedAt: baseDate.toIso8601String(),
      repetitions: reps,
      intervalDays: interval,
      easeFactor: ef,
      nextReviewDate: SrsService.formatDateKey(baseDate),
      srsStage: SrsStage.newCard,
      correctCount: 0,
      totalAttempts: 0,
      isStarred: false,
    );
  }

  group('SM-2 SrsService', () {
    test('progresses 1d -> 6d -> round(6 * EF) on Good (q=4)', () {
      final r1 = srs.calculateNext(
        currentRepetitions: 0,
        currentIntervalDays: 0,
        currentEaseFactor: 2.5,
        quality: 4,
        now: baseDate,
      );
      expect(r1.repetitions, 1);
      expect(r1.intervalDays, 1);
      expect(r1.nextReviewDate, '2026-06-02');
      expect(r1.srsStage, SrsStage.learning);

      final r2 = srs.calculateNext(
        currentRepetitions: r1.repetitions,
        currentIntervalDays: r1.intervalDays,
        currentEaseFactor: r1.easeFactor,
        quality: 4,
        now: baseDate,
      );
      expect(r2.repetitions, 2);
      expect(r2.intervalDays, 6);
      expect(r2.nextReviewDate, '2026-06-07');
      expect(r2.srsStage, SrsStage.reviewing);

      final r3 = srs.calculateNext(
        currentRepetitions: r2.repetitions,
        currentIntervalDays: r2.intervalDays,
        currentEaseFactor: r2.easeFactor,
        quality: 4,
        now: baseDate,
      );
      expect(r3.repetitions, 3);
      expect(r3.intervalDays, (6 * r2.easeFactor).round());
      expect(r3.isCorrect, isTrue);

      final r4 = srs.calculateNext(
        currentRepetitions: r3.repetitions,
        currentIntervalDays: r3.intervalDays,
        currentEaseFactor: r3.easeFactor,
        quality: 5,
        now: baseDate,
      );
      expect(r4.repetitions, 4);
      expect(r4.intervalDays >= 21, isTrue);
      expect(r4.srsStage, SrsStage.mastered);
    });

    test('resets repetitions to 0 and interval to 1d on lapse (q < 3)', () {
      final res = srs.calculateNext(
        currentRepetitions: 5,
        currentIntervalDays: 32,
        currentEaseFactor: 2.4,
        quality: 1,
        now: baseDate,
      );
      expect(res.isCorrect, isFalse);
      expect(res.repetitions, 0);
      expect(res.intervalDays, 1);
      expect(res.srsStage, SrsStage.learning);
    });

    test('enforces minimum Ease Factor floor of 1.3', () {
      var ef = 1.4;
      for (var i = 0; i < 6; i++) {
        final res = srs.calculateNext(
          currentRepetitions: 1,
          currentIntervalDays: 1,
          currentEaseFactor: ef,
          quality: 0,
          now: baseDate,
        );
        ef = res.easeFactor;
      }
      expect(ef, greaterThanOrEqualTo(1.3));
    });

    test('enforces dailyReviewCap strictly', () {
      final cards = List.generate(50, (_) => makeCard());
      final capped = srs.applyDailyCap(
        cards,
        dailyReviewCap: 40,
        completedToday: 12,
      );
      expect(capped.length, 28);

      final exhausted = srs.applyDailyCap(
        cards,
        dailyReviewCap: 40,
        completedToday: 40,
      );
      expect(exhausted, isEmpty);
    });
  });
}
