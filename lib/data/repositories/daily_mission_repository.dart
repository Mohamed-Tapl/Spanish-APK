import 'package:sqflite/sqflite.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/core/services/srs_service.dart';
import 'package:solara/data/models/daily_mission.dart';
import 'package:solara/data/models/word_entry.dart';

/// Manages the Daily Vocabulary Mission and enforces the Strict Unlock Rule:
/// ONLY words whose mastery test the user passes are unlocked into `personal_dictionary`.
/// Failed words stay in `retry_queue` until mastered.
class DailyMissionRepository {
  DailyMissionRepository(this._appDb);

  final AppDatabase _appDb;

  Future<DailyMission> getOrCreateTodayMission({
    required int dailyGoal,
    DateTime? now,
  }) async {
    final db = _appDb.db;
    final today = now ?? DateTime.now();
    final dateKey = SrsService.formatDateKey(today);

    final existing = await db.query(
      'daily_missions',
      where: 'date_key = ?',
      whereArgs: [dateKey],
      orderBy: 'position ASC',
    );

    if (existing.isEmpty) {
      await _buildMissionForDate(db, dateKey, dailyGoal);
    } else if (existing.length < dailyGoal) {
      // Top up if the user raised their daily goal mid-day
      final existingIds = existing.map((r) => r['word_id'] as String).toSet();
      await _topUpMissionForDate(
        db,
        dateKey,
        targetCount: dailyGoal,
        existingIds: existingIds,
        startPosition: existing.length,
      );
    }

    return _loadMission(db, dateKey);
  }

  Future<void> _buildMissionForDate(
    Database db,
    String dateKey,
    int dailyGoal,
  ) async {
    await _topUpMissionForDate(
      db,
      dateKey,
      targetCount: dailyGoal,
      existingIds: const {},
      startPosition: 0,
    );
  }

  Future<void> _topUpMissionForDate(
    Database db,
    String dateKey, {
    required int targetCount,
    required Set<String> existingIds,
    required int startPosition,
  }) async {
    final needed = targetCount - existingIds.length;
    if (needed <= 0) return;

    final selected = <({String wordId, bool isRetry})>[];
    final seen = Set<String>.from(existingIds);

    // 1. Prioritize words sitting in retry_queue (that are still locked)
    final retryRows = await db.rawQuery('''
      SELECT rq.word_id
      FROM retry_queue rq
      LEFT JOIN personal_dictionary pd ON pd.word_id = rq.word_id
      WHERE pd.word_id IS NULL
      ORDER BY rq.fail_count DESC, rq.added_at ASC
      LIMIT ?
    ''', [needed]);

    for (final row in retryRows) {
      final wid = row['word_id'] as String;
      if (seen.add(wid)) {
        selected.add((wordId: wid, isRetry: true));
      }
    }

    // 2. Fill remaining slots with next locked words in sequential CEFR curriculum order
    final remaining = needed - selected.length;
    if (remaining > 0) {
      final exclusions = seen.isEmpty
          ? ''
          : 'AND w.id NOT IN (${List.filled(seen.length, '?').join(',')})';
      final nextRows = await db.rawQuery('''
        SELECT w.id
        FROM words w
        LEFT JOIN personal_dictionary pd ON pd.word_id = w.id
        WHERE pd.word_id IS NULL $exclusions
        ORDER BY w.seq_order ASC
        LIMIT ?
      ''', [...seen, remaining]);

      for (final row in nextRows) {
        final wid = row['id'] as String;
        if (seen.add(wid)) {
          selected.add((wordId: wid, isRetry: false));
        }
      }
    }

    if (selected.isEmpty) return;

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var i = 0; i < selected.length; i++) {
        batch.insert(
          'daily_missions',
          {
            'date_key': dateKey,
            'word_id': selected[i].wordId,
            'position': startPosition + i,
            'studied': 0,
            'quiz_passed': 0,
            'quiz_failed': 0,
            'is_retry_word': selected[i].isRetry ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<DailyMission> _loadMission(Database db, String dateKey) async {
    final rows = await db.rawQuery('''
      SELECT dm.studied, dm.quiz_passed, dm.quiz_failed, dm.is_retry_word,
             w.*, CASE WHEN pd.word_id IS NOT NULL THEN 1 ELSE 0 END AS is_unlocked
      FROM daily_missions dm
      INNER JOIN words w ON w.id = dm.word_id
      LEFT JOIN personal_dictionary pd ON pd.word_id = w.id
      WHERE dm.date_key = ?
      ORDER BY dm.position ASC
    ''', [dateKey]);

    final words = <WordEntry>[];
    final studiedIds = <String>{};
    final passedIds = <String>{};
    final failedIds = <String>{};
    final retryIds = <String>{};

    for (final row in rows) {
      final word = WordEntry.fromJson(
        {...row, 'conjugations': row['conjugations_json']},
        seqOrder: (row['seq_order'] as int?) ?? 0,
      );
      words.add(word);
      if ((row['studied'] as int?) == 1) studiedIds.add(word.id);
      if ((row['quiz_passed'] as int?) == 1) passedIds.add(word.id);
      if ((row['quiz_failed'] as int?) == 1) failedIds.add(word.id);
      if ((row['is_retry_word'] as int?) == 1) retryIds.add(word.id);
    }

    return DailyMission(
      dateKey: dateKey,
      words: words,
      studiedIds: studiedIds,
      passedIds: passedIds,
      failedIds: failedIds,
      retryWordIds: retryIds,
    );
  }

  Future<void> markWordStudied({
    required String dateKey,
    required String wordId,
  }) async {
    await _appDb.db.update(
      'daily_missions',
      {'studied': 1},
      where: 'date_key = ? AND word_id = ?',
      whereArgs: [dateKey, wordId],
    );
  }

  Future<void> markAllStudied({required String dateKey}) async {
    await _appDb.db.update(
      'daily_missions',
      {'studied': 1},
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
  }

  /// Processes Mastery Quiz results inside a single transaction.
  ///
  /// STRICT UNLOCK RULE:
  /// - Passed words -> unlocked and inserted into `personal_dictionary` (and removed from `retry_queue`).
  /// - Failed words -> NOT inserted into `personal_dictionary`; inserted/incremented in `retry_queue`.
  Future<({int unlockedCount, int retryQueuedCount})> submitMasteryQuizResults({
    required String dateKey,
    required List<String> passedWordIds,
    required List<String> failedWordIds,
    DateTime? now,
  }) async {
    final db = _appDb.db;
    final timestamp = now ?? DateTime.now();
    final isoNow = timestamp.toIso8601String();
    final tomorrowKey =
        SrsService.formatDateKey(timestamp.add(const Duration(days: 1)));

    int newlyUnlocked = 0;
    int queuedForRetry = 0;

    await db.transaction((txn) async {
      for (final wid in passedWordIds) {
        await txn.update(
          'daily_missions',
          {'studied': 1, 'quiz_passed': 1, 'quiz_failed': 0},
          where: 'date_key = ? AND word_id = ?',
          whereArgs: [dateKey, wid],
        );

        final inserted = await txn.insert(
          'personal_dictionary',
          {
            'word_id': wid,
            'unlocked_at': isoNow,
            'repetitions': 1,
            'interval_days': 1,
            'ease_factor': 2.5,
            'next_review_date': tomorrowKey,
            'srs_stage': 'learning',
            'correct_count': 1,
            'total_attempts': 1,
            'is_starred': 0,
            'last_reviewed_at': isoNow,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        if (inserted > 0) newlyUnlocked++;

        await txn.delete(
          'retry_queue',
          where: 'word_id = ?',
          whereArgs: [wid],
        );
      }

      for (final wid in failedWordIds) {
        await txn.update(
          'daily_missions',
          {'studied': 1, 'quiz_passed': 0, 'quiz_failed': 1},
          where: 'date_key = ? AND word_id = ?',
          whereArgs: [dateKey, wid],
        );

        final existingRetry = await txn.query(
          'retry_queue',
          where: 'word_id = ?',
          whereArgs: [wid],
          limit: 1,
        );
        if (existingRetry.isEmpty) {
          await txn.insert('retry_queue', {
            'word_id': wid,
            'added_at': isoNow,
            'fail_count': 1,
          });
        } else {
          final currentFails = (existingRetry.first['fail_count'] as int?) ?? 1;
          await txn.update(
            'retry_queue',
            {'fail_count': currentFails + 1},
            where: 'word_id = ?',
            whereArgs: [wid],
          );
        }
        queuedForRetry++;
      }

      if (passedWordIds.isNotEmpty) {
        await txn.rawInsert('''
          INSERT INTO study_activity (date_key, words_learned, reviews_done, minutes_active)
          VALUES (?, ?, 0, 5)
          ON CONFLICT(date_key) DO UPDATE SET
            words_learned = words_learned + excluded.words_learned,
            minutes_active = minutes_active + 5
        ''', [dateKey, passedWordIds.length]);
      }
    });

    return (
      unlockedCount: newlyUnlocked,
      retryQueuedCount: queuedForRetry,
    );
  }

  Future<int> getRetryQueueCount() async {
    final res = await _appDb.db.rawQuery('''
      SELECT COUNT(*) AS c
      FROM retry_queue rq
      LEFT JOIN personal_dictionary pd ON pd.word_id = rq.word_id
      WHERE pd.word_id IS NULL
    ''');
    return Sqflite.firstIntValue(res) ?? 0;
  }
}
