import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' show Sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/core/services/backup_service.dart';
import 'package:solara/core/services/streak_service.dart';
import 'package:solara/data/models/app_settings.dart';
import 'package:solara/data/models/word_entry.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('StreakService & BackupService', () {
    test('protects missed day with freeze and auto-refills 2 freezes monthly',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final streakSvc = StreakService();

      // Active on May 30
      var st = await streakSvc.recordStudyActivity(
        prefs: prefs,
        freezeEnabled: true,
        now: DateTime(2026, 5, 30),
      );
      expect(st.currentStreak, 1);
      expect(st.freezesRemaining, 2);

      // Active on May 31 -> streak = 2
      st = await streakSvc.recordStudyActivity(
        prefs: prefs,
        freezeEnabled: true,
        now: DateTime(2026, 5, 31),
      );
      expect(st.currentStreak, 2);

      // Missed June 1, check on June 2 (new calendar month refills freezes to 2 first, then consumes 1)
      final evalJune2 = await streakSvc.loadAndEvaluate(
        prefs: prefs,
        freezeEnabled: true,
        now: DateTime(2026, 6, 2),
      );
      expect(evalJune2.currentStreak, 2);
      expect(evalJune2.freezeUsedNotice, isTrue);
      expect(evalJune2.freezesRemaining, 1);
    });

    test('exports and restores full SQLite progress snapshot cleanly',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final streakSvc = StreakService();
      final db = await AppDatabase.openAtPath(inMemoryDatabasePath);
      final backupSvc = BackupService(db, streakSvc);

      const word = WordEntry(
        id: 'a1_0001',
        seqOrder: 1,
        spanish: 'casa',
        article: 'la',
        gender: 'f',
        pos: 'noun',
        cefr: 'A1',
        phonetic: '/ˈka.sa/',
        english: 'house',
        arabic: 'منزل',
        exampleEs: 'Nuestra casa tiene luz.',
        exampleEn: 'Our house has light.',
        exampleAr: 'منزلنا فيه ضوء.',
        isFalseFriend: false,
      );
      await db.db.insert('words', word.toDbMap());
      await db.db.insert('personal_dictionary', {
        'word_id': 'a1_0001',
        'unlocked_at': '2026-06-01T10:00:00.000',
        'repetitions': 3,
        'interval_days': 12,
        'ease_factor': 2.5,
        'next_review_date': '2026-06-13',
        'srs_stage': 'reviewing',
        'correct_count': 3,
        'total_attempts': 3,
        'is_starred': 1,
      });
      await db.db.insert('study_activity', {
        'date_key': '2026-06-01',
        'words_learned': 15,
        'reviews_done': 10,
        'minutes_active': 12,
      });

      const originalSettings = AppSettings(
        dailyWordGoal: 20,
        dailyReviewCap: 60,
        arabicDisplayMode: ArabicDisplayMode.alwaysShow,
        ttsAccent: 'es-MX',
      );

      final exportedJson = await backupSvc.exportBackupJsonString(
        prefs: prefs,
        settings: originalSettings,
      );

      // Wipe progress
      await backupSvc.resetAllUserProgress(prefs);
      expect(
        Sqflite.firstIntValue(
          await db.db.rawQuery('SELECT COUNT(*) FROM personal_dictionary'),
        ),
        0,
      );

      // Restore from JSON
      AppSettings? restoredSettings;
      final summary = await backupSvc.restoreFromJsonString(
        jsonText: exportedJson,
        prefs: prefs,
        onSettingsRestored: (s) async {
          restoredSettings = s;
        },
      );

      expect(summary.personalWordsRestored, 1);
      expect(summary.activityDaysRestored, 1);
      expect(restoredSettings?.dailyWordGoal, 20);
      expect(restoredSettings?.ttsAccent, 'es-MX');
      expect(restoredSettings?.arabicDisplayMode, ArabicDisplayMode.alwaysShow);

      final pdRows = await db.db.query('personal_dictionary');
      expect(pdRows.length, 1);
      expect(pdRows.first['is_starred'], 1);

      await db.close();
    });
  });
}
