import 'package:sqflite/sqflite.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/core/services/srs_service.dart';
import 'package:solara/data/datasources/database_seeder.dart';
import 'package:solara/data/models/roadmap_milestone.dart';

class RoadmapRepository {
  RoadmapRepository(this._appDb, this._seeder);

  final AppDatabase _appDb;
  final DatabaseSeeder _seeder;
  List<RoadmapMilestone>? _cachedAssets;

  Future<List<RoadmapMilestone>> getMilestones() async {
    _cachedAssets ??= await _seeder.loadRoadmapAssets();
    final db = _appDb.db;

    final progressRows = await db.query('milestone_progress');
    final progressMap = {
      for (final r in progressRows) r['milestone_id'] as String: r,
    };

    final unlockedWordRows =
        await db.query('personal_dictionary', columns: ['word_id']);
    final unlockedWordIds =
        unlockedWordRows.map((r) => r['word_id'] as String).toSet();

    return _cachedAssets!.map((ms) {
      final p = progressMap[ms.id];
      final unlockedInSet =
          ms.wordIds.where((wid) => unlockedWordIds.contains(wid)).length;
      if (p == null) {
        return ms.copyWith(
          isUnlocked: ms.order == 1,
          unlockedWordsInSet: unlockedInSet,
        );
      }
      return ms.copyWith(
        isUnlocked: (p['is_unlocked'] as int?) == 1 || ms.order == 1,
        grammarCompleted: (p['grammar_completed'] as int?) == 1,
        bossExamPassed: (p['boss_exam_passed'] as int?) == 1,
        bestExamScore: (p['best_exam_score'] as int?) ?? 0,
        unlockedWordsInSet: unlockedInSet,
      );
    }).toList();
  }

  Future<void> markGrammarCompleted(String milestoneId) async {
    final db = _appDb.db;
    final existing = await db.query(
      'milestone_progress',
      where: 'milestone_id = ?',
      whereArgs: [milestoneId],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert('milestone_progress', {
        'milestone_id': milestoneId,
        'is_unlocked': 1,
        'grammar_completed': 1,
        'boss_exam_passed': 0,
        'best_exam_score': 0,
      });
    } else {
      await db.update(
        'milestone_progress',
        {'grammar_completed': 1},
        where: 'milestone_id = ?',
        whereArgs: [milestoneId],
      );
    }
  }

  /// Saves Boss Exam result. If [scorePercent] >= 80, marks passed and unlocks next milestone!
  Future<bool> submitBossExamResult({
    required RoadmapMilestone milestone,
    required int scorePercent,
  }) async {
    final db = _appDb.db;
    final passed = scorePercent >= milestone.passingScorePercent;
    final allMilestones = await getMilestones();

    await db.transaction((txn) async {
      final existing = await txn.query(
        'milestone_progress',
        where: 'milestone_id = ?',
        whereArgs: [milestone.id],
        limit: 1,
      );
      final prevBest =
          existing.isEmpty ? 0 : ((existing.first['best_exam_score'] as int?) ?? 0);
      final prevPassed = existing.isNotEmpty &&
          (existing.first['boss_exam_passed'] as int?) == 1;
      final bestScore = scorePercent > prevBest ? scorePercent : prevBest;

      await txn.insert(
        'milestone_progress',
        {
          'milestone_id': milestone.id,
          'is_unlocked': 1,
          'grammar_completed': existing.isEmpty
              ? 0
              : ((existing.first['grammar_completed'] as int?) ?? 0),
          'boss_exam_passed': (passed || prevPassed) ? 1 : 0,
          'best_exam_score': bestScore,
          'completed_at':
              passed ? DateTime.now().toIso8601String() : null,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      if (passed) {
        final nextIndex =
            allMilestones.indexWhere((m) => m.order == milestone.order + 1);
        if (nextIndex != -1) {
          final nextMs = allMilestones[nextIndex];
          final nextExisting = await txn.query(
            'milestone_progress',
            where: 'milestone_id = ?',
            whereArgs: [nextMs.id],
            limit: 1,
          );
          if (nextExisting.isEmpty) {
            await txn.insert('milestone_progress', {
              'milestone_id': nextMs.id,
              'is_unlocked': 1,
              'grammar_completed': 0,
              'boss_exam_passed': 0,
              'best_exam_score': 0,
            });
          } else {
            await txn.update(
              'milestone_progress',
              {'is_unlocked': 1},
              where: 'milestone_id = ?',
              whereArgs: [nextMs.id],
            );
          }
        }
      }

      final dateKey = SrsService.formatDateKey(DateTime.now());
      await txn.rawInsert('''
        INSERT INTO study_activity (date_key, words_learned, reviews_done, minutes_active)
        VALUES (?, 0, ?, 5)
        ON CONFLICT(date_key) DO UPDATE SET
          reviews_done = reviews_done + excluded.reviews_done,
          minutes_active = minutes_active + 5
      ''', [dateKey, milestone.questionCount]);
    });

    return passed;
  }
}
