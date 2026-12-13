import 'package:solara/data/models/personal_word.dart';

/// Result of computing one SM-2 spaced repetition review.
class SrsReviewOutcome {
  const SrsReviewOutcome({
    required this.repetitions,
    required this.intervalDays,
    required this.easeFactor,
    required this.nextReviewDate,
    required this.srsStage,
    required this.isCorrect,
  });

  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final String nextReviewDate;
  final SrsStage srsStage;
  final bool isCorrect;
}

/// Pure SM-2 Spaced Repetition Engine (`lib/core/services/srs_service.dart`).
///
/// Quality scale (`q` in 0..5):
/// - 1: Again (lapse -> reset repetitions to 0, interval = 1 day)
/// - 3: Hard
/// - 4: Good
/// - 5: Easy
class SrsService {
  const SrsService();

  static String formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  SrsReviewOutcome calculateNext({
    required int currentRepetitions,
    required int currentIntervalDays,
    required double currentEaseFactor,
    required int quality,
    DateTime? now,
  }) {
    final q = quality.clamp(0, 5);
    final today = now ?? DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    // Classic SM-2 Ease Factor update with 1.3 floor
    double nextEf =
        currentEaseFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
    if (nextEf < 1.3) {
      nextEf = 1.3;
    }

    int nextReps;
    int nextInterval;
    final bool isCorrect = q >= 3;

    if (!isCorrect) {
      nextReps = 0;
      nextInterval = 1;
    } else {
      nextReps = currentRepetitions + 1;
      if (nextReps == 1) {
        nextInterval = 1;
      } else if (nextReps == 2) {
        nextInterval = 6;
      } else {
        final base = currentIntervalDays <= 0 ? 6 : currentIntervalDays;
        nextInterval = (base * nextEf).round().clamp(1, 3650);
      }
      if (q == 3 && nextInterval > 2) {
        // Gentle interval dampening on "Hard"
        nextInterval = (nextInterval * 0.8).round().clamp(1, 3650);
      } else if (q == 5 && nextReps >= 2) {
        // Bonus spacing on "Easy"
        nextInterval = (nextInterval * 1.15).round().clamp(1, 3650);
      }
    }

    final SrsStage nextStage;
    if (nextReps == 0) {
      nextStage = SrsStage.learning;
    } else if (nextReps == 1) {
      nextStage = SrsStage.learning;
    } else if (nextInterval >= 21 && nextReps >= 4) {
      nextStage = SrsStage.mastered;
    } else {
      nextStage = SrsStage.reviewing;
    }

    final nextDate = normalizedToday.add(Duration(days: nextInterval));
    return SrsReviewOutcome(
      repetitions: nextReps,
      intervalDays: nextInterval,
      easeFactor: double.parse(nextEf.toStringAsFixed(3)),
      nextReviewDate: formatDateKey(nextDate),
      srsStage: nextStage,
      isCorrect: isCorrect,
    );
  }

  /// Human-readable preview label for review rating buttons (e.g. "1d", "6d", "15d").
  String previewIntervalLabel({
    required PersonalWord word,
    required int quality,
  }) {
    final outcome = calculateNext(
      currentRepetitions: word.repetitions,
      currentIntervalDays: word.intervalDays,
      currentEaseFactor: word.easeFactor,
      quality: quality,
    );
    if (outcome.intervalDays == 1) return '1d';
    if (outcome.intervalDays >= 30) {
      final months = (outcome.intervalDays / 30).round();
      return '${months}mo';
    }
    return '${outcome.intervalDays}d';
  }

  /// Applies the configurable Daily Review Cap so due queues never overwhelm.
  List<PersonalWord> applyDailyCap(
    List<PersonalWord> dueWords, {
    required int dailyReviewCap,
    required int completedToday,
  }) {
    final remaining = (dailyReviewCap - completedToday).clamp(0, dailyReviewCap);
    if (remaining == 0) return const [];
    if (dueWords.length <= remaining) return dueWords;
    return dueWords.sublist(0, remaining);
  }
}
