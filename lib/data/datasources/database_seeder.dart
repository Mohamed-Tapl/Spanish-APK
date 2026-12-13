import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/data/models/phrase_entry.dart';
import 'package:solara/data/models/roadmap_milestone.dart';
import 'package:solara/data/models/word_entry.dart';

/// Seeds the SQLite database on first launch from bundled offline JSON assets.
class DatabaseSeeder {
  static const List<String> wordAssetFiles = [
    'assets/data/words_a1.json',
    'assets/data/words_a2.json',
    'assets/data/words_b1.json',
    'assets/data/words_b2.json',
  ];

  static const String phrasesAsset = 'assets/data/phrases.json';
  static const String dialoguesAsset = 'assets/data/dialogues.json';
  static const String roadmapAsset = 'assets/data/roadmap.json';

  /// Checks whether the database already has the full seeded lexicon, and if not,
  /// inserts all words, phrases, and initial milestone state inside a batch transaction.
  Future<void> seedIfNeeded(
    AppDatabase appDb, {
    void Function(double progress, String label)? onProgress,
  }) async {
    final db = appDb.db;
    final wordCountRes = await db.rawQuery('SELECT COUNT(*) AS c FROM words');
    final phraseCountRes =
        await db.rawQuery('SELECT COUNT(*) AS c FROM phrases');
    final wordCount = Sqflite.firstIntValue(wordCountRes) ?? 0;
    final phraseCount = Sqflite.firstIntValue(phraseCountRes) ?? 0;

    if (wordCount >= 3000 && phraseCount >= 200) {
      await _ensureFirstMilestoneUnlocked(db);
      onProgress?.call(1.0, 'Ready');
      return;
    }

    onProgress?.call(0.1, 'Loading 3,000 Spanish words...');
    final List<WordEntry> allWords = [];
    int seqOrder = 1;

    for (var i = 0; i < wordAssetFiles.length; i++) {
      final raw = await rootBundle.loadString(wordAssetFiles[i]);
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      for (final item in decoded) {
        allWords.add(
          WordEntry.fromJson(
            item as Map<String, dynamic>,
            seqOrder: seqOrder++,
          ),
        );
      }
      onProgress?.call(0.15 + (i + 1) * 0.14, 'Prepared ${allWords.length} words...');
    }

    onProgress?.call(0.75, 'Loading situational phrasebook...');
    final phrasesRaw = await rootBundle.loadString(phrasesAsset);
    final List<dynamic> phrasesJson = jsonDecode(phrasesRaw) as List<dynamic>;
    final List<PhraseEntry> allPhrases = phrasesJson
        .map((e) => PhraseEntry.fromJson(e as Map<String, dynamic>))
        .toList();

    onProgress?.call(0.85, 'Indexing offline SQLite dictionary...');
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final word in allWords) {
        batch.insert(
          'words',
          word.toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final phrase in allPhrases) {
        batch.insert(
          'phrases',
          phrase.toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });

    await _ensureFirstMilestoneUnlocked(db);
    onProgress?.call(1.0, 'Solara offline library ready');
  }

  Future<void> _ensureFirstMilestoneUnlocked(Database db) async {
    final existing = await db.query(
      'milestone_progress',
      where: 'milestone_id = ?',
      whereArgs: ['ms_a1_1'],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert(
        'milestone_progress',
        {
          'milestone_id': 'ms_a1_1',
          'is_unlocked': 1,
          'grammar_completed': 0,
          'boss_exam_passed': 0,
          'best_exam_score': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<List<RoadmapMilestone>> loadRoadmapAssets() async {
    final raw = await rootBundle.loadString(roadmapAsset);
    final decoded = jsonDecode(raw);
    final List<dynamic> list = decoded is Map<String, dynamic>
        ? (decoded['milestones'] as List<dynamic>? ?? const [])
        : (decoded as List<dynamic>);
    return list
        .map((e) => RoadmapMilestone.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
