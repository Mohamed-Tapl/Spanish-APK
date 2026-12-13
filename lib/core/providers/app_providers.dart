import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solara/core/database/app_database.dart';
import 'package:solara/core/services/backup_service.dart';
import 'package:solara/core/services/srs_service.dart';
import 'package:solara/core/services/streak_service.dart';
import 'package:solara/core/services/tts_service.dart';
import 'package:solara/data/datasources/database_seeder.dart';
import 'package:solara/data/models/app_settings.dart';
import 'package:solara/data/repositories/analytics_repository.dart';
import 'package:solara/data/repositories/daily_mission_repository.dart';
import 'package:solara/data/repositories/phrasebook_repository.dart';
import 'package:solara/data/repositories/roadmap_repository.dart';
import 'package:solara/data/repositories/srs_repository.dart';
import 'package:solara/data/repositories/word_repository.dart';

// Overridden in main() after initialization
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw StateError('appDatabaseProvider must be overridden in main()');
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('sharedPreferencesProvider must be overridden in main()');
});

final databaseSeederProvider = Provider<DatabaseSeeder>((ref) {
  return DatabaseSeeder();
});

final srsServiceProvider = Provider<SrsService>((ref) {
  return const SrsService();
});

final streakServiceProvider = Provider<StreakService>((ref) {
  return StreakService();
});

final ttsServiceProvider = Provider<TtsService>((ref) {
  return TtsService();
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    ref.watch(appDatabaseProvider),
    ref.watch(streakServiceProvider),
  );
});

// Repositories
final wordRepositoryProvider = Provider<WordRepository>((ref) {
  return WordRepository(ref.watch(appDatabaseProvider));
});

final dailyMissionRepositoryProvider = Provider<DailyMissionRepository>((ref) {
  return DailyMissionRepository(ref.watch(appDatabaseProvider));
});

final srsRepositoryProvider = Provider<SrsRepository>((ref) {
  return SrsRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(srsServiceProvider),
  );
});

final phrasebookRepositoryProvider = Provider<PhrasebookRepository>((ref) {
  return PhrasebookRepository(ref.watch(appDatabaseProvider));
});

final roadmapRepositoryProvider = Provider<RoadmapRepository>((ref) {
  return RoadmapRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(databaseSeederProvider),
  );
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(ref.watch(appDatabaseProvider));
});

// Settings Notifier
class SettingsNotifier extends Notifier<AppSettings> {
  static const String _prefsKey = 'solara_app_settings_v1';

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_prefsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return AppSettings.fromJson(map);
      } catch (_) {}
    }
    return const AppSettings();
  }

  Future<void> _save(AppSettings next) async {
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_prefsKey, jsonEncode(next.toJson()));
  }

  Future<void> setDailyWordGoal(int goal) =>
      _save(state.copyWith(dailyWordGoal: goal));

  Future<void> setDailyReviewCap(int cap) =>
      _save(state.copyWith(dailyReviewCap: cap));

  Future<void> setArabicDisplayMode(ArabicDisplayMode mode) =>
      _save(state.copyWith(arabicDisplayMode: mode));

  Future<void> setTtsAccent(String accent) async {
    await _save(state.copyWith(ttsAccent: accent));
    await ref.read(ttsControllerProvider.notifier).selectAccent(accent);
  }

  Future<void> setDarkMode(bool dark) => _save(state.copyWith(isDarkMode: dark));

  Future<void> setStreakFreezeEnabled(bool enabled) =>
      _save(state.copyWith(streakFreezeEnabled: enabled));

  Future<void> setCommuteAudioEnabled(bool enabled) =>
      _save(state.copyWith(commuteAudioEnabled: enabled));

  Future<void> applyRestoredSettings(AppSettings restored) => _save(restored);
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

// Streak Notifier
class StreakNotifier extends AsyncNotifier<StreakState> {
  @override
  Future<StreakState> build() async {
    final prefs = ref.watch(sharedPreferencesProvider);
    final settings = ref.watch(settingsProvider);
    final svc = ref.watch(streakServiceProvider);
    return svc.loadAndEvaluate(
      prefs: prefs,
      freezeEnabled: settings.streakFreezeEnabled,
    );
  }

  Future<void> recordTodayActivity() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final settings = ref.read(settingsProvider);
    final svc = ref.read(streakServiceProvider);
    final next = await svc.recordStudyActivity(
      prefs: prefs,
      freezeEnabled: settings.streakFreezeEnabled,
    );
    state = AsyncData(next);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final streakProvider =
    AsyncNotifierProvider<StreakNotifier, StreakState>(StreakNotifier.new);

// TTS Notifier
class TtsController extends Notifier<TtsState> {
  @override
  TtsState build() {
    final tts = ref.watch(ttsServiceProvider);
    final accent = ref.watch(settingsProvider.select((s) => s.ttsAccent));
    tts.onStateChanged = () {
      state = state.copyWith(
        status: tts.voiceStatus,
        activeAccent: tts.currentAccent,
        isSpeaking: tts.isSpeaking,
      );
    };
    Future.microtask(() => tts.init(accent: accent));
    return TtsState(activeAccent: accent);
  }

  Future<void> selectAccent(String accent) async {
    final tts = ref.read(ttsServiceProvider);
    final status = await tts.checkAndSelectAccent(accent);
    state = state.copyWith(activeAccent: accent, status: status);
  }

  Future<void> speakNormal(String text) =>
      ref.read(ttsServiceProvider).speakNormal(text);

  Future<void> speakSlow(String text) =>
      ref.read(ttsServiceProvider).speakSlow(text);

  Future<void> stop() => ref.read(ttsServiceProvider).stop();

  Future<bool> openSystemSettings() =>
      ref.read(ttsServiceProvider).openSystemTtsSettings();

  void dismissNotice() {
    state = state.copyWith(noticeDismissed: true);
  }
}

final ttsControllerProvider =
    NotifierProvider<TtsController, TtsState>(TtsController.new);

/// Global revision counter incremented whenever user progress mutates so Today,
/// Library, Roadmap, and Profile refresh smoothly without stale UI.
final progressRevisionProvider = StateProvider<int>((ref) => 0);

/// Active bottom navigation tab index (`0=Today`, `1=Library`, `2=Roadmap`, `3=Profile`).
final activeTabIndexProvider = StateProvider<int>((ref) => 0);
