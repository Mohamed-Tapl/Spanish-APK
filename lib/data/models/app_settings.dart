/// Arabic translation visibility modes across the entire application.
enum ArabicDisplayMode {
  tapToPeek('tap_to_peek', 'Tap-to-Peek'),
  autoShowHard('auto_show_hard', 'Auto-Show on Hard Phrases'),
  alwaysShow('always_show', 'Always Show'),
  off('off', 'Off');

  const ArabicDisplayMode(this.storageKey, this.label);
  final String storageKey;
  final String label;

  static ArabicDisplayMode fromKey(String? key) {
    return ArabicDisplayMode.values.firstWhere(
      (m) => m.storageKey == key,
      orElse: () => ArabicDisplayMode.tapToPeek,
    );
  }
}

/// Immutable user preferences persisted offline via SharedPreferences.
class AppSettings {
  const AppSettings({
    this.dailyWordGoal = 15,
    this.dailyReviewCap = 40,
    this.arabicDisplayMode = ArabicDisplayMode.tapToPeek,
    this.ttsAccent = 'es-ES',
    this.isDarkMode = true,
    this.streakFreezeEnabled = true,
    this.commuteAudioEnabled = true,
  });

  final int dailyWordGoal;
  final int dailyReviewCap;
  final ArabicDisplayMode arabicDisplayMode;
  final String ttsAccent;
  final bool isDarkMode;
  final bool streakFreezeEnabled;
  final bool commuteAudioEnabled;

  static const List<int> allowedDailyWordGoals = [10, 15, 20, 30];
  static const List<int> allowedDailyReviewCaps = [20, 40, 60, 100];

  AppSettings copyWith({
    int? dailyWordGoal,
    int? dailyReviewCap,
    ArabicDisplayMode? arabicDisplayMode,
    String? ttsAccent,
    bool? isDarkMode,
    bool? streakFreezeEnabled,
    bool? commuteAudioEnabled,
  }) {
    return AppSettings(
      dailyWordGoal: dailyWordGoal ?? this.dailyWordGoal,
      dailyReviewCap: dailyReviewCap ?? this.dailyReviewCap,
      arabicDisplayMode: arabicDisplayMode ?? this.arabicDisplayMode,
      ttsAccent: ttsAccent ?? this.ttsAccent,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      streakFreezeEnabled: streakFreezeEnabled ?? this.streakFreezeEnabled,
      commuteAudioEnabled: commuteAudioEnabled ?? this.commuteAudioEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'dailyWordGoal': dailyWordGoal,
        'dailyReviewCap': dailyReviewCap,
        'arabicDisplayMode': arabicDisplayMode.storageKey,
        'ttsAccent': ttsAccent,
        'isDarkMode': isDarkMode,
        'streakFreezeEnabled': streakFreezeEnabled,
        'commuteAudioEnabled': commuteAudioEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final goal = (json['dailyWordGoal'] as int?) ?? 15;
    final cap = (json['dailyReviewCap'] as int?) ?? 40;
    return AppSettings(
      dailyWordGoal: allowedDailyWordGoals.contains(goal) ? goal : 15,
      dailyReviewCap: allowedDailyReviewCaps.contains(cap) ? cap : 40,
      arabicDisplayMode:
          ArabicDisplayMode.fromKey(json['arabicDisplayMode'] as String?),
      ttsAccent: (json['ttsAccent'] as String?) == 'es-MX' ? 'es-MX' : 'es-ES',
      isDarkMode: (json['isDarkMode'] as bool?) ?? true,
      streakFreezeEnabled: (json['streakFreezeEnabled'] as bool?) ?? true,
      commuteAudioEnabled: (json['commuteAudioEnabled'] as bool?) ?? true,
    );
  }
}
