/// Single day entry for the 16-week (112-day) GitHub-style activity heatmap.
class StudyActivityDay {
  const StudyActivityDay({
    required this.dateKey,
    required this.wordsLearned,
    required this.reviewsDone,
    required this.minutesActive,
  });

  final String dateKey;
  final int wordsLearned;
  final int reviewsDone;
  final int minutesActive;

  int get totalScore => wordsLearned * 2 + reviewsDone + minutesActive;

  int get intensityLevel {
    final s = totalScore;
    if (s <= 0) return 0;
    if (s <= 6) return 1;
    if (s <= 18) return 2;
    if (s <= 35) return 3;
    return 4;
  }

  factory StudyActivityDay.fromDb(Map<String, dynamic> row) {
    return StudyActivityDay(
      dateKey: row['date_key'] as String,
      wordsLearned: (row['words_learned'] as int?) ?? 0,
      reviewsDone: (row['reviews_done'] as int?) ?? 0,
      minutesActive: (row['minutes_active'] as int?) ?? 0,
    );
  }
}

/// Analytics summary displayed on Profile & Settings.
class ProfileAnalytics {
  const ProfileAnalytics({
    required this.personalCount,
    required this.masteredCount,
    required this.totalWords,
    required this.retentionRatePercent,
    required this.cefrUnlockedCounts,
    required this.cefrTotalCounts,
    required this.heatmapDays,
  });

  final int personalCount;
  final int masteredCount;
  final int totalWords;
  final double retentionRatePercent;
  final Map<String, int> cefrUnlockedCounts;
  final Map<String, int> cefrTotalCounts;
  final List<StudyActivityDay> heatmapDays;
}
