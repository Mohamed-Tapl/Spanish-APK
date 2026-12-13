import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/core/services/srs_service.dart';
import 'package:solara/data/datasources/database_seeder.dart';
import 'package:solara/data/models/dialogue_entry.dart';
import 'package:solara/data/models/phrase_entry.dart';

class PhrasebookRepository {
  PhrasebookRepository(this._appDb);

  final AppDatabase _appDb;
  List<DialogueEntry>? _cachedDialogues;

  static const List<({String id, String title})> orderedCategories = [
    (id: 'airport_travel', title: 'Airport & Travel'),
    (id: 'restaurants_cafes', title: 'Restaurants & Cafes'),
    (id: 'birthdays_celebrations', title: 'Birthdays & Celebrations'),
    (id: 'living_room_home', title: 'Living Room & Home'),
    (id: 'bedroom_daily_routine', title: 'Bedroom & Daily Routine'),
    (id: 'bathroom_personal_care', title: 'Bathroom & Personal Care'),
    (id: 'shopping_bargaining', title: 'Shopping & Bargaining'),
    (id: 'socializing_small_talk', title: 'Socializing & Small Talk'),
    (id: 'emergencies_pharmacy', title: 'Emergencies & Pharmacy'),
    (id: 'work_university', title: 'Work & University'),
  ];

  Future<List<PhraseCategoryInfo>> getCategoriesSummary() async {
    final db = _appDb.db;
    final phraseCounts = await db.rawQuery(
      'SELECT category_id, COUNT(*) AS cnt FROM phrases GROUP BY category_id',
    );
    final phraseMap = <String, int>{
      for (final r in phraseCounts)
        r['category_id'] as String: (r['cnt'] as int?) ?? 0,
    };

    final dialogues = await _loadAllDialoguesRaw();
    final progressRows = await db.query('dialogue_progress');
    final completedIds = <String>{
      for (final r in progressRows)
        if ((r['completed'] as int?) == 1) r['dialogue_id'] as String,
    };

    return orderedCategories.map((cat) {
      final catDialogues =
          dialogues.where((d) => d.categoryId == cat.id).toList();
      final done = catDialogues.where((d) => completedIds.contains(d.id)).length;
      return PhraseCategoryInfo(
        id: cat.id,
        title: cat.title,
        phraseCount: phraseMap[cat.id] ?? 0,
        dialogueCount: catDialogues.length,
        completedDialogues: done,
      );
    }).toList();
  }

  Future<List<PhraseEntry>> getPhrasesByCategory(
    String categoryId, {
    String query = '',
  }) async {
    final db = _appDb.db;
    final args = <Object?>[categoryId];
    var searchSql = '';
    final q = query.trim();
    if (q.isNotEmpty) {
      searchSql =
          'AND (LOWER(p.spanish) LIKE ? OR LOWER(p.english) LIKE ? OR p.arabic LIKE ?)';
      args.addAll(['%${q.toLowerCase()}%', '%${q.toLowerCase()}%', '%$q%']);
    }

    final rows = await db.rawQuery('''
      SELECT p.*, CASE WHEN pb.phrase_id IS NOT NULL THEN 1 ELSE 0 END AS is_bookmarked
      FROM phrases p
      LEFT JOIN phrase_bookmarks pb ON pb.phrase_id = p.id
      WHERE p.category_id = ? $searchSql
      ORDER BY p.id ASC
    ''', args);

    return rows.map(PhraseEntry.fromJson).toList();
  }

  Future<void> togglePhraseBookmark(String phraseId, bool currentlyBookmarked) async {
    final db = _appDb.db;
    if (currentlyBookmarked) {
      await db.delete(
        'phrase_bookmarks',
        where: 'phrase_id = ?',
        whereArgs: [phraseId],
      );
    } else {
      await db.insert(
        'phrase_bookmarks',
        {
          'phrase_id': phraseId,
          'created_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<DialogueEntry>> _loadAllDialoguesRaw() async {
    if (_cachedDialogues != null) return _cachedDialogues!;
    final raw = await rootBundle.loadString(DatabaseSeeder.dialoguesAsset);
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    _cachedDialogues = decoded
        .map((e) => DialogueEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedDialogues!;
  }

  Future<List<DialogueEntry>> getDialoguesByCategory(String categoryId) async {
    final all = await _loadAllDialoguesRaw();
    final rows = await _appDb.db.query('dialogue_progress');
    final progressById = {
      for (final r in rows) r['dialogue_id'] as String: r,
    };

    return all.where((d) => d.categoryId == categoryId).map((d) {
      final p = progressById[d.id];
      if (p == null) return d;
      return d.copyWith(
        isCompleted: (p['completed'] as int?) == 1,
        bestScore: (p['best_score'] as int?) ?? 0,
      );
    }).toList();
  }

  Future<void> saveDialogueCompletion({
    required String dialogueId,
    required int scorePercent,
  }) async {
    final db = _appDb.db;
    final existing = await db.query(
      'dialogue_progress',
      where: 'dialogue_id = ?',
      whereArgs: [dialogueId],
      limit: 1,
    );
    final prevBest =
        existing.isEmpty ? 0 : ((existing.first['best_score'] as int?) ?? 0);
    final nextBest = scorePercent > prevBest ? scorePercent : prevBest;

    await db.insert(
      'dialogue_progress',
      {
        'dialogue_id': dialogueId,
        'completed': 1,
        'best_score': nextBest,
        'completed_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final dateKey = SrsService.formatDateKey(DateTime.now());
    await db.rawInsert('''
      INSERT INTO study_activity (date_key, words_learned, reviews_done, minutes_active)
      VALUES (?, 0, 1, 2)
      ON CONFLICT(date_key) DO UPDATE SET
        reviews_done = reviews_done + 1,
        minutes_active = minutes_active + 2
    ''', [dateKey]);
  }
}
