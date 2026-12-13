import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/core/services/streak_service.dart';
import 'package:solara/data/models/app_settings.dart';

class BackupRestoreSummary {
  const BackupRestoreSummary({
    required this.personalWordsRestored,
    required this.activityDaysRestored,
    required this.milestonesRestored,
    required this.exportedAt,
  });

  final int personalWordsRestored;
  final int activityDaysRestored;
  final int milestonesRestored;
  final String exportedAt;
}

/// Local JSON Export / Import & Database Reset service so user progress
/// survives APK reinstalls and updates completely offline.
class BackupService {
  BackupService(this._appDb, this._streakService);

  final AppDatabase _appDb;
  final StreakService _streakService;

  static const int backupFormatVersion = 1;

  /// Generates a complete JSON snapshot of all user progress, settings, and streaks.
  Future<Map<String, dynamic>> buildBackupMap({
    required SharedPreferences prefs,
    required AppSettings settings,
  }) async {
    final db = _appDb.db;
    final personal = await db.query('personal_dictionary');
    final missions = await db.query('daily_missions');
    final retryQueue = await db.query('retry_queue');
    final activity = await db.query('study_activity');
    final milestones = await db.query('milestone_progress');
    final bookmarks = await db.query('phrase_bookmarks');
    final dialogues = await db.query('dialogue_progress');

    final streakState = await _streakService.loadAndEvaluate(
      prefs: prefs,
      freezeEnabled: settings.streakFreezeEnabled,
    );

    return {
      'app': 'Solara',
      'version': backupFormatVersion,
      'exported_at': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'streak': streakState.toJson(),
      'tables': {
        'personal_dictionary': personal,
        'daily_missions': missions,
        'retry_queue': retryQueue,
        'study_activity': activity,
        'milestone_progress': milestones,
        'phrase_bookmarks': bookmarks,
        'dialogue_progress': dialogues,
      },
    };
  }

  Future<String> exportBackupJsonString({
    required SharedPreferences prefs,
    required AppSettings settings,
  }) async {
    final map = await buildBackupMap(prefs: prefs, settings: settings);
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Writes backup JSON to temporary app storage and triggers Android Share sheet.
  Future<File> exportAndShareFile({
    required SharedPreferences prefs,
    required AppSettings settings,
  }) async {
    final jsonStr = await exportBackupJsonString(
      prefs: prefs,
      settings: settings,
    );
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final file = File(p.join(dir.path, 'solara_backup_$stamp.json'));
    await file.writeAsString(jsonStr, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'Solara Spanish Progress Backup',
        text: 'Solara offline progress backup ($stamp)',
      ),
    );
    return file;
  }

  /// Opens file picker (`file_picker ^12.3.0` API) and restores from selected `.json` file.
  Future<BackupRestoreSummary?> pickAndRestoreBackup({
    required SharedPreferences prefs,
    required Future<void> Function(AppSettings) onSettingsRestored,
  }) async {
    final List<PlatformFile> files = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (files.isEmpty) return null;

    final picked = files.first;
    String jsonText;
    if (picked.bytes != null) {
      jsonText = utf8.decode(picked.bytes!);
    } else if (picked.path != null) {
      jsonText = await File(picked.path!).readAsString();
    } else {
      throw const FormatException('Unable to read selected backup file.');
    }

    return restoreFromJsonString(
      jsonText: jsonText,
      prefs: prefs,
      onSettingsRestored: onSettingsRestored,
    );
  }

  /// Validates and restores a JSON backup snapshot inside a single SQLite transaction.
  Future<BackupRestoreSummary> restoreFromJsonString({
    required String jsonText,
    required SharedPreferences prefs,
    required Future<void> Function(AppSettings) onSettingsRestored,
  }) async {
    final dynamic decoded = jsonDecode(jsonText);
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'Solara') {
      throw const FormatException('Invalid Solara backup file.');
    }

    final tables = decoded['tables'];
    if (tables is! Map<String, dynamic>) {
      throw const FormatException('Backup missing tables payload.');
    }

    final db = _appDb.db;
    int personalCount = 0;
    int activityCount = 0;
    int milestoneCount = 0;

    await db.transaction((txn) async {
      await txn.delete('personal_dictionary');
      await txn.delete('daily_missions');
      await txn.delete('retry_queue');
      await txn.delete('study_activity');
      await txn.delete('milestone_progress');
      await txn.delete('phrase_bookmarks');
      await txn.delete('dialogue_progress');

      Future<int> insertRows(String tableName) async {
        final rawList = tables[tableName];
        if (rawList is! List) return 0;
        int count = 0;
        for (final row in rawList) {
          if (row is Map<String, dynamic>) {
            await txn.insert(
              tableName,
              row,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
            count++;
          }
        }
        return count;
      }

      personalCount = await insertRows('personal_dictionary');
      await insertRows('daily_missions');
      await insertRows('retry_queue');
      activityCount = await insertRows('study_activity');
      milestoneCount = await insertRows('milestone_progress');
      await insertRows('phrase_bookmarks');
      await insertRows('dialogue_progress');

      // Guarantee milestone 1 remains unlocked
      await txn.insert(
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
    });

    final rawSettings = decoded['settings'];
    if (rawSettings is Map<String, dynamic>) {
      await onSettingsRestored(AppSettings.fromJson(rawSettings));
    }

    final rawStreak = decoded['streak'];
    if (rawStreak is Map<String, dynamic>) {
      await _streakService.restoreFromJson(prefs, rawStreak);
    }

    return BackupRestoreSummary(
      personalWordsRestored: personalCount,
      activityDaysRestored: activityCount,
      milestonesRestored: milestoneCount,
      exportedAt: (decoded['exported_at'] as String?) ?? '',
    );
  }

  /// Clears all user progress tables while keeping the seeded 3,000-word & 200-phrase lexicon intact.
  Future<void> resetAllUserProgress(SharedPreferences prefs) async {
    final db = _appDb.db;
    await db.transaction((txn) async {
      await txn.delete('personal_dictionary');
      await txn.delete('daily_missions');
      await txn.delete('retry_queue');
      await txn.delete('study_activity');
      await txn.delete('milestone_progress');
      await txn.delete('phrase_bookmarks');
      await txn.delete('dialogue_progress');
      await txn.insert(
        'milestone_progress',
        {
          'milestone_id': 'ms_a1_1',
          'is_unlocked': 1,
          'grammar_completed': 0,
          'boss_exam_passed': 0,
          'best_exam_score': 0,
        },
      );
    });
    await _streakService.reset(prefs);
  }
}
