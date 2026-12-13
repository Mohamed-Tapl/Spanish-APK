import 'package:sqflite/sqflite.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/core/services/srs_service.dart';
import 'package:solara/data/models/personal_word.dart';

class SrsRepository {
  SrsRepository(this._appDb, this._srsService);

  final AppDatabase _appDb;
  final SrsService _srsService;

  Future<int> getReviewsDoneToday({DateTime? now}) async {
    final dateKey = SrsService.formatDateKey(now ?? DateTime.now());
    final rows = await _appDb.db.query(
      'study_activity',
      columns: ['reviews_done'],
      where: 'date_key = ?',
      whereArgs: [dateKey],
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    return (rows.first['reviews_done'] as int?) ?? 0;
  }

  Future<int> getTotalDueCount({DateTime? now}) async {
    final dateKey = SrsService.formatDateKey(now ?? DateTime.now());
    final res = await _appDb.db.rawQuery('''
      SELECT COUNT(*) AS c
      FROM personal_dictionary
      WHERE next_review_date <= ?
    ''', [dateKey]);
    return Sqflite.firstIntValue(res) ?? 0;
  }

  /// Returns due SRS cards ordered by urgency, capped by [dailyReviewCap].
  Future<List<PersonalWord>> getDueReviews({
    required int dailyReviewCap,
    DateTime? now,
  }) async {
    final today = now ?? DateTime.now();
    final dateKey = SrsService.formatDateKey(today);
    final doneToday = await getReviewsDoneToday(now: today);
    final remaining = (dailyReviewCap - doneToday).clamp(0, dailyReviewCap);
    if (remaining == 0) return const [];

    final rows = await _appDb.db.rawQuery('''
      SELECT w.*, pd.*
      FROM personal_dictionary pd
      INNER JOIN words w ON w.id = pd.word_id
      WHERE pd.next_review_date <= ?
      ORDER BY pd.next_review_date ASC, pd.ease_factor ASC
      LIMIT ?
    ''', [dateKey, remaining]);

    return rows.map(PersonalWord.fromJoinedRow).toList();
  }

  /// Applies SM-2 update for one reviewed word and logs daily review activity.
  Future<SrsReviewOutcome> recordReview({
    required PersonalWord card,
    required int quality,
    DateTime? now,
  }) async {
    final today = now ?? DateTime.now();
    final dateKey = SrsService.formatDateKey(today);
    final outcome = _srsService.calculateNext(
      currentRepetitions: card.repetitions,
      currentIntervalDays: card.intervalDays,
      currentEaseFactor: card.easeFactor,
      quality: quality,
      now: today,
    );

    await _appDb.db.transaction((txn) async {
      await txn.update(
        'personal_dictionary',
        {
          'repetitions': outcome.repetitions,
          'interval_days': outcome.intervalDays,
          'ease_factor': outcome.easeFactor,
          'next_review_date': outcome.nextReviewDate,
          'srs_stage': outcome.srsStage.key,
          'correct_count': card.correctCount + (outcome.isCorrect ? 1 : 0),
          'total_attempts': card.totalAttempts + 1,
          'last_reviewed_at': today.toIso8601String(),
        },
        where: 'word_id = ?',
        whereArgs: [card.word.id],
      );

      await txn.rawInsert('''
        INSERT INTO study_activity (date_key, words_learned, reviews_done, minutes_active)
        VALUES (?, 0, 1, 1)
        ON CONFLICT(date_key) DO UPDATE SET
          reviews_done = reviews_done + 1,
          minutes_active = minutes_active + 1
      ''', [dateKey]);
    });

    return outcome;
  }

  Future<List<PersonalWord>> getPersonalWords({
    String query = '',
    SrsStage? stageFilter,
    bool starredOnly = false,
  }) async {
    final where = <String>[];
    final args = <Object?>[];

    final q = query.trim();
    if (q.isNotEmpty) {
      where.add(
        '(w.spanish_norm LIKE ? OR w.english_norm LIKE ? OR w.arabic LIKE ?)',
      );
      args.addAll(['%${q.toLowerCase()}%', '%${q.toLowerCase()}%', '%$q%']);
    }
    if (stageFilter != null) {
      where.add('pd.srs_stage = ?');
      args.add(stageFilter.key);
    }
    if (starredOnly) {
      where.add('pd.is_starred = 1');
    }

    final whereClause = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await _appDb.db.rawQuery('''
      SELECT w.*, pd.*
      FROM personal_dictionary pd
      INNER JOIN words w ON w.id = pd.word_id
      $whereClause
      ORDER BY pd.unlocked_at DESC, w.seq_order ASC
    ''', args);
    return rows.map(PersonalWord.fromJoinedRow).toList();
  }

  Future<void> toggleStarred(String wordId, bool currentStarred) async {
    await _appDb.db.update(
      'personal_dictionary',
      {'is_starred': currentStarred ? 0 : 1},
      where: 'word_id = ?',
      whereArgs: [wordId],
    );
  }

  /// Builds a Custom Cram Quiz pool from Personal Dictionary words.
  Future<List<PersonalWord>> getCramPool({
    bool starredOnly = false,
    bool weakOnly = false,
    int limit = 20,
  }) async {
    final where = <String>[];
    if (starredOnly) where.add('pd.is_starred = 1');
    if (weakOnly) {
      where.add(
        "(pd.srs_stage IN ('new', 'learning') OR (pd.total_attempts > 0 AND (pd.correct_count * 1.0 / pd.total_attempts) < 0.75))",
      );
    }
    final whereClause = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await _appDb.db.rawQuery('''
      SELECT w.*, pd.*
      FROM personal_dictionary pd
      INNER JOIN words w ON w.id = pd.word_id
      $whereClause
      ORDER BY RANDOM()
      LIMIT ?
    ''', [limit]);
    return rows.map(PersonalWord.fromJoinedRow).toList();
  }

  /// Draws cards for Commute Mode from Personal Dictionary + active Roadmap words.
  Future<List<PersonalWord>> getCommuteDeck({int limit = 25}) async {
    final personalRows = await _appDb.db.rawQuery('''
      SELECT w.*, pd.*
      FROM personal_dictionary pd
      INNER JOIN words w ON w.id = pd.word_id
      ORDER BY CASE WHEN pd.next_review_date <= ? THEN 0 ELSE 1 END, RANDOM()
      LIMIT ?
    ''', [SrsService.formatDateKey(DateTime.now()), limit]);

    final results = personalRows.map(PersonalWord.fromJoinedRow).toList();
    if (results.length >= limit) return results;

    // Supplement with A1/A2 active roadmap words if personal dictionary is still small
    final needed = limit - results.length;
    final existingIds = results.map((e) => e.word.id).toSet();
    final exclusion = existingIds.isEmpty
        ? ''
        : 'AND w.id NOT IN (${List.filled(existingIds.length, '?').join(',')})';
    final extraRows = await _appDb.db.rawQuery('''
      SELECT w.*,
             '' AS unlocked_at,
             0 AS repetitions,
             1 AS interval_days,
             2.5 AS ease_factor,
             '' AS next_review_date,
             'new' AS srs_stage,
             0 AS correct_count,
             0 AS total_attempts,
             0 AS is_starred,
             NULL AS last_reviewed_at
      FROM words w
      WHERE w.cefr IN ('A1', 'A2') $exclusion
      ORDER BY w.seq_order ASC
      LIMIT ?
    ''', [...existingIds, needed]);

    results.addAll(extraRows.map(PersonalWord.fromJoinedRow));
    return results;
  }

  Future<void> logCommuteSession({
    required int cardsReviewed,
    required int minutesSpent,
    DateTime? now,
  }) async {
    final dateKey = SrsService.formatDateKey(now ?? DateTime.now());
    await _appDb.db.rawInsert('''
      INSERT INTO study_activity (date_key, words_learned, reviews_done, minutes_active)
      VALUES (?, 0, ?, ?)
      ON CONFLICT(date_key) DO UPDATE SET
        reviews_done = reviews_done + excluded.reviews_done,
        minutes_active = minutes_active + excluded.minutes_active
    ''', [dateKey, cardsReviewed, minutesSpent.clamp(1, 30)]);
  }
}
