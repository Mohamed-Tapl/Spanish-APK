import 'package:sqflite/sqflite.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/core/services/srs_service.dart';
import 'package:solara/data/models/study_activity_day.dart';

class AnalyticsRepository {
  AnalyticsRepository(this._appDb);

  final AppDatabase _appDb;

  Future<ProfileAnalytics> loadAnalytics({DateTime? now}) async {
    final db = _appDb.db;
    final today = now ?? DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);

    final totalWords = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM words'),
        ) ??
        3000;
    final personalCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM personal_dictionary'),
        ) ??
        0;
    final masteredCount = Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM personal_dictionary WHERE srs_stage = 'mastered'",
          ),
        ) ??
        0;

    final retentionRows = await db.rawQuery('''
      SELECT SUM(correct_count) AS c_sum, SUM(total_attempts) AS t_sum
      FROM personal_dictionary
    ''');
    final cSum = (retentionRows.first['c_sum'] as int?) ?? 0;
    final tSum = (retentionRows.first['t_sum'] as int?) ?? 0;
    final retentionRate = tSum <= 0 ? 100.0 : (cSum / tSum) * 100.0;

    // Per-CEFR totals & unlocked counts
    final totalByCefrRows = await db.rawQuery(
      'SELECT cefr, COUNT(*) AS cnt FROM words GROUP BY cefr',
    );
    final cefrTotals = <String, int>{
      for (final r in totalByCefrRows)
        r['cefr'] as String: (r['cnt'] as int?) ?? 0,
    };

    final unlockedByCefrRows = await db.rawQuery('''
      SELECT w.cefr, COUNT(*) AS cnt
      FROM personal_dictionary pd
      INNER JOIN words w ON w.id = pd.word_id
      GROUP BY w.cefr
    ''');
    final cefrUnlocked = <String, int>{
      for (final r in unlockedByCefrRows)
        r['cefr'] as String: (r['cnt'] as int?) ?? 0,
    };

    // 16-week (112 days) GitHub-style heatmap grid ending today
    final startDay = todayNorm.subtract(const Duration(days: 111));
    final startKey = SrsService.formatDateKey(startDay);
    final activityRows = await db.query(
      'study_activity',
      where: 'date_key >= ?',
      whereArgs: [startKey],
    );
    final activityMap = <String, StudyActivityDay>{
      for (final r in activityRows)
        r['date_key'] as String: StudyActivityDay.fromDb(r),
    };

    final heatmapDays = <StudyActivityDay>[];
    for (var i = 0; i < 112; i++) {
      final day = startDay.add(Duration(days: i));
      final key = SrsService.formatDateKey(day);
      heatmapDays.add(
        activityMap[key] ??
            StudyActivityDay(
              dateKey: key,
              wordsLearned: 0,
              reviewsDone: 0,
              minutesActive: 0,
            ),
      );
    }

    return ProfileAnalytics(
      personalCount: personalCount,
      masteredCount: masteredCount,
      totalWords: totalWords,
      retentionRatePercent: retentionRate,
      cefrUnlockedCounts: cefrUnlocked,
      cefrTotalCounts: cefrTotals,
      heatmapDays: heatmapDays,
    );
  }
}
