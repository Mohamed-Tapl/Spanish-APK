import 'package:solara/data/models/word_entry.dart';

/// SRS mastery stages.
enum SrsStage {
  newCard('new', 'New'),
  learning('learning', 'Learning'),
  reviewing('reviewing', 'Reviewing'),
  mastered('mastered', 'Mastered');

  const SrsStage(this.key, this.label);
  final String key;
  final String label;

  static SrsStage fromKey(String? raw) {
    return SrsStage.values.firstWhere(
      (s) => s.key == raw,
      orElse: () => SrsStage.newCard,
    );
  }
}

/// Unlocked Personal Dictionary word joined with its SM-2 SRS state.
class PersonalWord {
  const PersonalWord({
    required this.word,
    required this.unlockedAt,
    required this.repetitions,
    required this.intervalDays,
    required this.easeFactor,
    required this.nextReviewDate,
    required this.srsStage,
    required this.correctCount,
    required this.totalAttempts,
    required this.isStarred,
    this.lastReviewedAt,
  });

  final WordEntry word;
  final String unlockedAt;
  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final String nextReviewDate; // yyyy-MM-dd
  final SrsStage srsStage;
  final int correctCount;
  final int totalAttempts;
  final bool isStarred;
  final String? lastReviewedAt;

  double get accuracyPercent {
    if (totalAttempts <= 0) return 100.0;
    return (correctCount / totalAttempts) * 100.0;
  }

  PersonalWord copyWith({
    WordEntry? word,
    String? unlockedAt,
    int? repetitions,
    int? intervalDays,
    double? easeFactor,
    String? nextReviewDate,
    SrsStage? srsStage,
    int? correctCount,
    int? totalAttempts,
    bool? isStarred,
    String? lastReviewedAt,
  }) {
    return PersonalWord(
      word: word ?? this.word,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      repetitions: repetitions ?? this.repetitions,
      intervalDays: intervalDays ?? this.intervalDays,
      easeFactor: easeFactor ?? this.easeFactor,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      srsStage: srsStage ?? this.srsStage,
      correctCount: correctCount ?? this.correctCount,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      isStarred: isStarred ?? this.isStarred,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }

  factory PersonalWord.fromJoinedRow(Map<String, dynamic> row) {
    return PersonalWord(
      word: WordEntry.fromJson(
        {
          ...row,
          'conjugations': row['conjugations_json'],
          'is_unlocked': 1,
        },
        seqOrder: (row['seq_order'] as int?) ?? 0,
      ),
      unlockedAt: row['unlocked_at'] as String,
      repetitions: (row['repetitions'] as int?) ?? 0,
      intervalDays: (row['interval_days'] as int?) ?? 1,
      easeFactor: (row['ease_factor'] as num?)?.toDouble() ?? 2.5,
      nextReviewDate: row['next_review_date'] as String,
      srsStage: SrsStage.fromKey(row['srs_stage'] as String?),
      correctCount: (row['correct_count'] as int?) ?? 0,
      totalAttempts: (row['total_attempts'] as int?) ?? 0,
      isStarred: (row['is_starred'] as int?) == 1,
      lastReviewedAt: row['last_reviewed_at'] as String?,
    );
  }
}
