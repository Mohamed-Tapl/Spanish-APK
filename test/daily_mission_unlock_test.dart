import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' show Sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/data/models/word_entry.dart';
import 'package:solara/data/repositories/daily_mission_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Daily Mission Strict Unlock Rule (SQLite)', () {
    late AppDatabase appDb;
    late DailyMissionRepository missionRepo;

    setUp(() async {
      appDb = await AppDatabase.openAtPath(inMemoryDatabasePath);
      missionRepo = DailyMissionRepository(appDb);

      // Seed first 20 real A1 entries from assets/data/words_a1.json
      final raw = File('assets/data/words_a1.json').readAsStringSync();
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      await appDb.db.transaction((txn) async {
        final batch = txn.batch();
        for (var i = 0; i < 20; i++) {
          final w = WordEntry.fromJson(
            decoded[i] as Map<String, dynamic>,
            seqOrder: i + 1,
          );
          batch.insert('words', w.toDbMap());
        }
        await batch.commit(noResult: true);
      });
    });

    tearDown(() async {
      await appDb.close();
    });

    test('unlocks only passed words and holds failed words in retry_queue',
        () async {
      final day1 = DateTime(2026, 6, 10);
      final mission = await missionRepo.getOrCreateTodayMission(
        dailyGoal: 10,
        now: day1,
      );
      expect(mission.words.length, 10);

      final passed = mission.words.take(7).map((w) => w.id).toList();
      final failed = mission.words.skip(7).map((w) => w.id).toList();

      final outcome = await missionRepo.submitMasteryQuizResults(
        dateKey: mission.dateKey,
        passedWordIds: passed,
        failedWordIds: failed,
        now: day1,
      );

      expect(outcome.unlockedCount, 7);
      expect(outcome.retryQueuedCount, 3);
      expect(await missionRepo.getRetryQueueCount(), 3);

      // Verify personal_dictionary strictly contains ONLY passed words
      final pdRows = await appDb.db.query('personal_dictionary');
      final pdIds = pdRows.map((r) => r['word_id'] as String).toSet();
      expect(pdIds, equals(passed.toSet()));
      for (final fId in failed) {
        expect(pdIds.contains(fId), isFalse);
      }

      // Next day mission pulls the 3 failed words first from retry_queue
      final day2 = DateTime(2026, 6, 11);
      final mission2 = await missionRepo.getOrCreateTodayMission(
        dailyGoal: 5,
        now: day2,
      );
      expect(mission2.words.length, 5);
      for (final fId in failed) {
        expect(mission2.words.any((w) => w.id == fId), isTrue);
        expect(mission2.retryWordIds.contains(fId), isTrue);
      }

      // Pass all 5 words on Day 2 -> retry queue clears to 0
      await missionRepo.submitMasteryQuizResults(
        dateKey: mission2.dateKey,
        passedWordIds: mission2.words.map((w) => w.id).toList(),
        failedWordIds: const [],
        now: day2,
      );
      expect(await missionRepo.getRetryQueueCount(), 0);
      final finalPdCount = Sqflite.firstIntValue(
        await appDb.db.rawQuery('SELECT COUNT(*) FROM personal_dictionary'),
      );
      expect(finalPdCount, 12);
    });
  });
}
