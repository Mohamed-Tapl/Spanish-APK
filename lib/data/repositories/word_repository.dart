import 'package:sqflite/sqflite.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/data/models/word_entry.dart';

class DictionaryFilter {
  const DictionaryFilter({
    this.query = '',
    this.cefr,
    this.pos,
    this.gender,
    this.falseFriendsOnly = false,
    this.unlockStatus, // null = all, true = unlocked, false = locked
  });

  final String query;
  final String? cefr;
  final String? pos;
  final String? gender;
  final bool falseFriendsOnly;
  final bool? unlockStatus;

  DictionaryFilter copyWith({
    String? query,
    String? cefr,
    bool clearCefr = false,
    String? pos,
    bool clearPos = false,
    String? gender,
    bool clearGender = false,
    bool? falseFriendsOnly,
    bool? unlockStatus,
    bool clearUnlockStatus = false,
  }) {
    return DictionaryFilter(
      query: query ?? this.query,
      cefr: clearCefr ? null : (cefr ?? this.cefr),
      pos: clearPos ? null : (pos ?? this.pos),
      gender: clearGender ? null : (gender ?? this.gender),
      falseFriendsOnly: falseFriendsOnly ?? this.falseFriendsOnly,
      unlockStatus:
          clearUnlockStatus ? null : (unlockStatus ?? this.unlockStatus),
    );
  }
}

class WordRepository {
  WordRepository(this._appDb);

  final AppDatabase _appDb;

  Future<List<WordEntry>> searchWords(
    DictionaryFilter filter, {
    int limit = 120,
    int offset = 0,
  }) async {
    final db = _appDb.db;
    final where = <String>[];
    final args = <Object?>[];

    final q = filter.query.trim();
    if (q.isNotEmpty) {
      final norm = normalizeSpanishText(q);
      final lower = q.toLowerCase();
      where.add(
        '(w.spanish_norm LIKE ? OR w.english_norm LIKE ? OR w.arabic LIKE ? OR w.spanish LIKE ?)',
      );
      args.addAll(['%$norm%', '%$lower%', '%$q%', '%$q%']);
    }

    if (filter.cefr != null) {
      where.add('w.cefr = ?');
      args.add(filter.cefr);
    }
    if (filter.pos != null) {
      where.add('w.pos = ?');
      args.add(filter.pos);
    }
    if (filter.gender != null) {
      where.add('w.gender = ?');
      args.add(filter.gender);
    }
    if (filter.falseFriendsOnly) {
      where.add('w.is_false_friend = 1');
    }
    if (filter.unlockStatus == true) {
      where.add('pd.word_id IS NOT NULL');
    } else if (filter.unlockStatus == false) {
      where.add('pd.word_id IS NULL');
    }

    final whereClause = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await db.rawQuery('''
      SELECT w.*, CASE WHEN pd.word_id IS NOT NULL THEN 1 ELSE 0 END AS is_unlocked
      FROM words w
      LEFT JOIN personal_dictionary pd ON pd.word_id = w.id
      $whereClause
      ORDER BY w.seq_order ASC
      LIMIT ? OFFSET ?
    ''', [...args, limit, offset]);

    return rows.map((row) {
      return WordEntry.fromJson(
        {...row, 'conjugations': row['conjugations_json']},
        seqOrder: (row['seq_order'] as int?) ?? 0,
      );
    }).toList();
  }

  Future<int> countFiltered(DictionaryFilter filter) async {
    final db = _appDb.db;
    final where = <String>[];
    final args = <Object?>[];

    final q = filter.query.trim();
    if (q.isNotEmpty) {
      final norm = normalizeSpanishText(q);
      final lower = q.toLowerCase();
      where.add(
        '(w.spanish_norm LIKE ? OR w.english_norm LIKE ? OR w.arabic LIKE ? OR w.spanish LIKE ?)',
      );
      args.addAll(['%$norm%', '%$lower%', '%$q%', '%$q%']);
    }
    if (filter.cefr != null) {
      where.add('w.cefr = ?');
      args.add(filter.cefr);
    }
    if (filter.pos != null) {
      where.add('w.pos = ?');
      args.add(filter.pos);
    }
    if (filter.gender != null) {
      where.add('w.gender = ?');
      args.add(filter.gender);
    }
    if (filter.falseFriendsOnly) {
      where.add('w.is_false_friend = 1');
    }
    if (filter.unlockStatus == true) {
      where.add('pd.word_id IS NOT NULL');
    } else if (filter.unlockStatus == false) {
      where.add('pd.word_id IS NULL');
    }

    final whereClause = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final res = await db.rawQuery('''
      SELECT COUNT(*) AS c
      FROM words w
      LEFT JOIN personal_dictionary pd ON pd.word_id = w.id
      $whereClause
    ''', args);
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<WordEntry?> getWordById(String id) async {
    final db = _appDb.db;
    final rows = await db.rawQuery('''
      SELECT w.*, CASE WHEN pd.word_id IS NOT NULL THEN 1 ELSE 0 END AS is_unlocked
      FROM words w
      LEFT JOIN personal_dictionary pd ON pd.word_id = w.id
      WHERE w.id = ?
      LIMIT 1
    ''', [id]);
    if (rows.isEmpty) return null;
    final row = rows.first;
    return WordEntry.fromJson(
      {...row, 'conjugations': row['conjugations_json']},
      seqOrder: (row['seq_order'] as int?) ?? 0,
    );
  }

  Future<List<WordEntry>> getWordsByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final db = _appDb.db;
    final placeholders = List.filled(ids.length, '?').join(',');
    final rows = await db.rawQuery('''
      SELECT w.*, CASE WHEN pd.word_id IS NOT NULL THEN 1 ELSE 0 END AS is_unlocked
      FROM words w
      LEFT JOIN personal_dictionary pd ON pd.word_id = w.id
      WHERE w.id IN ($placeholders)
      ORDER BY w.seq_order ASC
    ''', ids);
    return rows
        .map(
          (row) => WordEntry.fromJson(
            {...row, 'conjugations': row['conjugations_json']},
            seqOrder: (row['seq_order'] as int?) ?? 0,
          ),
        )
        .toList();
  }

  /// Fetches verbs for the Standalone Verb Conjugation Drill.
  Future<List<WordEntry>> getVerbs({String? cefr, int limit = 200}) async {
    final db = _appDb.db;
    final where = <String>["w.pos = 'verb'", 'w.conjugations_json IS NOT NULL'];
    final args = <Object?>[];
    if (cefr != null && cefr != 'ALL') {
      where.add('w.cefr = ?');
      args.add(cefr);
    }
    final rows = await db.rawQuery('''
      SELECT w.*, CASE WHEN pd.word_id IS NOT NULL THEN 1 ELSE 0 END AS is_unlocked
      FROM words w
      LEFT JOIN personal_dictionary pd ON pd.word_id = w.id
      WHERE ${where.join(' AND ')}
      ORDER BY w.seq_order ASC
      LIMIT ?
    ''', [...args, limit]);
    return rows
        .map(
          (row) => WordEntry.fromJson(
            {...row, 'conjugations': row['conjugations_json']},
            seqOrder: (row['seq_order'] as int?) ?? 0,
          ),
        )
        .toList();
  }

  /// Fetches distractors for active-recall quizzes from the same CEFR/POS pool.
  Future<List<WordEntry>> getDistractorsFor(
    WordEntry target, {
    int count = 3,
  }) async {
    final db = _appDb.db;
    final rows = await db.rawQuery('''
      SELECT w.*, 0 AS is_unlocked
      FROM words w
      WHERE w.id != ? AND w.cefr = ?
      ORDER BY RANDOM()
      LIMIT ?
    ''', [target.id, target.cefr, count]);
    return rows
        .map(
          (row) => WordEntry.fromJson(
            {...row, 'conjugations': row['conjugations_json']},
            seqOrder: (row['seq_order'] as int?) ?? 0,
          ),
        )
        .toList();
  }
}
