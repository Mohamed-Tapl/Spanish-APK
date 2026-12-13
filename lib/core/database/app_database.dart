import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Offline SQLite database manager for Solara with full indexes across 3,000+ entries.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;
  static const int schemaVersion = 1;
  static const String dbFileName = 'solara_spanish.db';

  static Future<AppDatabase> openProduction() async {
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, dbFileName);
    final db = await openDatabase(
      path,
      version: schemaVersion,
      onCreate: _onCreate,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
    );
    return AppDatabase._(db);
  }

  /// Opens an isolated SQLite database (e.g. `inMemoryDatabasePath` in unit tests).
  static Future<AppDatabase> openAtPath(String path) async {
    final db = await openDatabase(
      path,
      version: schemaVersion,
      onCreate: _onCreate,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
    );
    return AppDatabase._(db);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE words (
        id TEXT PRIMARY KEY,
        seq_order INTEGER NOT NULL,
        spanish TEXT NOT NULL,
        spanish_norm TEXT NOT NULL,
        article TEXT,
        gender TEXT,
        pos TEXT NOT NULL,
        cefr TEXT NOT NULL,
        phonetic TEXT NOT NULL,
        english TEXT NOT NULL,
        english_norm TEXT NOT NULL,
        arabic TEXT NOT NULL,
        example_es TEXT NOT NULL,
        example_en TEXT NOT NULL,
        example_ar TEXT NOT NULL,
        is_false_friend INTEGER NOT NULL DEFAULT 0,
        false_friend_note TEXT,
        conjugations_json TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE personal_dictionary (
        word_id TEXT PRIMARY KEY,
        unlocked_at TEXT NOT NULL,
        repetitions INTEGER NOT NULL DEFAULT 0,
        interval_days INTEGER NOT NULL DEFAULT 1,
        ease_factor REAL NOT NULL DEFAULT 2.5,
        next_review_date TEXT NOT NULL,
        srs_stage TEXT NOT NULL DEFAULT 'new',
        correct_count INTEGER NOT NULL DEFAULT 0,
        total_attempts INTEGER NOT NULL DEFAULT 0,
        is_starred INTEGER NOT NULL DEFAULT 0,
        last_reviewed_at TEXT,
        FOREIGN KEY (word_id) REFERENCES words(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_missions (
        date_key TEXT NOT NULL,
        word_id TEXT NOT NULL,
        position INTEGER NOT NULL,
        studied INTEGER NOT NULL DEFAULT 0,
        quiz_passed INTEGER NOT NULL DEFAULT 0,
        quiz_failed INTEGER NOT NULL DEFAULT 0,
        is_retry_word INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (date_key, word_id),
        FOREIGN KEY (word_id) REFERENCES words(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE retry_queue (
        word_id TEXT PRIMARY KEY,
        added_at TEXT NOT NULL,
        fail_count INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (word_id) REFERENCES words(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE study_activity (
        date_key TEXT PRIMARY KEY,
        words_learned INTEGER NOT NULL DEFAULT 0,
        reviews_done INTEGER NOT NULL DEFAULT 0,
        minutes_active INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE milestone_progress (
        milestone_id TEXT PRIMARY KEY,
        is_unlocked INTEGER NOT NULL DEFAULT 0,
        grammar_completed INTEGER NOT NULL DEFAULT 0,
        boss_exam_passed INTEGER NOT NULL DEFAULT 0,
        best_exam_score INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE phrases (
        id TEXT PRIMARY KEY,
        category_id TEXT NOT NULL,
        category_title TEXT NOT NULL,
        cefr TEXT NOT NULL,
        spanish TEXT NOT NULL,
        phonetic TEXT NOT NULL,
        english TEXT NOT NULL,
        arabic TEXT NOT NULL,
        cultural_note_ar TEXT NOT NULL DEFAULT '',
        is_hard INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE phrase_bookmarks (
        phrase_id TEXT PRIMARY KEY,
        created_at TEXT NOT NULL,
        FOREIGN KEY (phrase_id) REFERENCES phrases(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE dialogue_progress (
        dialogue_id TEXT PRIMARY KEY,
        completed INTEGER NOT NULL DEFAULT 0,
        best_score INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT
      )
    ''');

    // Performance indexes for instant search and filtering across 3,000+ entries
    await db.execute('CREATE INDEX idx_words_seq ON words(seq_order)');
    await db.execute('CREATE INDEX idx_words_spanish_norm ON words(spanish_norm)');
    await db.execute('CREATE INDEX idx_words_english_norm ON words(english_norm)');
    await db.execute('CREATE INDEX idx_words_cefr_pos ON words(cefr, pos)');
    await db.execute('CREATE INDEX idx_words_gender ON words(gender)');
    await db.execute('CREATE INDEX idx_words_false_friend ON words(is_false_friend)');

    await db.execute(
      'CREATE INDEX idx_pd_next_review ON personal_dictionary(next_review_date)',
    );
    await db.execute(
      'CREATE INDEX idx_pd_stage ON personal_dictionary(srs_stage)',
    );
    await db.execute(
      'CREATE INDEX idx_pd_starred ON personal_dictionary(is_starred)',
    );
    await db.execute(
      'CREATE INDEX idx_phrases_category ON phrases(category_id)',
    );
  }

  Future<void> close() => db.close();
}
