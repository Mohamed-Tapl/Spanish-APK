import 'package:shared_preferences/shared_preferences.dart';
import 'package:solara/core/services/srs_service.dart';

class StreakState {
  const StreakState({
    required this.currentStreak,
    required this.longestStreak,
    required this.freezesRemaining,
    required this.lastActiveDate,
    required this.lastFreezeRefillMonth,
    this.freezeUsedNotice = false,
  });

  final int currentStreak;
  final int longestStreak;
  final int freezesRemaining;
  final String? lastActiveDate;
  final String lastFreezeRefillMonth;
  final bool freezeUsedNotice;

  static const int maxMonthlyFreezes = 2;

  StreakState copyWith({
    int? currentStreak,
    int? longestStreak,
    int? freezesRemaining,
    String? lastActiveDate,
    String? lastFreezeRefillMonth,
    bool? freezeUsedNotice,
  }) {
    return StreakState(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      freezesRemaining: freezesRemaining ?? this.freezesRemaining,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      lastFreezeRefillMonth:
          lastFreezeRefillMonth ?? this.lastFreezeRefillMonth,
      freezeUsedNotice: freezeUsedNotice ?? this.freezeUsedNotice,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'freezesRemaining': freezesRemaining,
        'lastActiveDate': lastActiveDate,
        'lastFreezeRefillMonth': lastFreezeRefillMonth,
      };
}

/// Manages daily study streaks and automatic monthly Streak Freezes (2/month).
class StreakService {
  static const _kCurrent = 'streak_current';
  static const _kLongest = 'streak_longest';
  static const _kFreezes = 'streak_freezes_remaining';
  static const _kLastActive = 'streak_last_active_date';
  static const _kLastRefill = 'streak_last_refill_month';

  static String monthKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}';

  /// Loads state and performs monthly freeze refill (2 free freezes/month) +
  /// missed-day freeze check when [freezeEnabled] is true.
  Future<StreakState> loadAndEvaluate({
    required SharedPreferences prefs,
    required bool freezeEnabled,
    DateTime? now,
  }) async {
    final today = now ?? DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final currentMonth = monthKey(todayNorm);

    int current = prefs.getInt(_kCurrent) ?? 0;
    int longest = prefs.getInt(_kLongest) ?? 0;
    int freezes = prefs.getInt(_kFreezes) ?? StreakState.maxMonthlyFreezes;
    final String? lastActive = prefs.getString(_kLastActive);
    String lastRefill = prefs.getString(_kLastRefill) ?? currentMonth;
    bool freezeUsed = false;

    // Auto-refill 2 free freezes at the start of every new calendar month
    if (lastRefill != currentMonth) {
      freezes = StreakState.maxMonthlyFreezes;
      lastRefill = currentMonth;
      await prefs.setInt(_kFreezes, freezes);
      await prefs.setString(_kLastRefill, lastRefill);
    }

    if (lastActive != null && lastActive.isNotEmpty && current > 0) {
      final parsed = DateTime.tryParse(lastActive);
      if (parsed != null) {
        final lastNorm = DateTime(parsed.year, parsed.month, parsed.day);
        final diffDays = todayNorm.difference(lastNorm).inDays;

        if (diffDays > 1) {
          final missedDays = diffDays - 1;
          if (freezeEnabled && freezes >= missedDays) {
            freezes -= missedDays;
            freezeUsed = true;
            // Advance lastActive to yesterday so streak stays alive for today
            final yesterday = todayNorm.subtract(const Duration(days: 1));
            final yKey = SrsService.formatDateKey(yesterday);
            await prefs.setInt(_kFreezes, freezes);
            await prefs.setString(_kLastActive, yKey);
            return StreakState(
              currentStreak: current,
              longestStreak: longest,
              freezesRemaining: freezes,
              lastActiveDate: yKey,
              lastFreezeRefillMonth: lastRefill,
              freezeUsedNotice: freezeUsed,
            );
          } else {
            current = 0;
            await prefs.setInt(_kCurrent, 0);
          }
        }
      }
    }

    return StreakState(
      currentStreak: current,
      longestStreak: longest,
      freezesRemaining: freezes,
      lastActiveDate: lastActive,
      lastFreezeRefillMonth: lastRefill,
      freezeUsedNotice: freezeUsed,
    );
  }

  /// Records activity for today, incrementing streak if not yet logged today.
  Future<StreakState> recordStudyActivity({
    required SharedPreferences prefs,
    required bool freezeEnabled,
    DateTime? now,
  }) async {
    final state = await loadAndEvaluate(
      prefs: prefs,
      freezeEnabled: freezeEnabled,
      now: now,
    );
    final today = now ?? DateTime.now();
    final todayKey = SrsService.formatDateKey(today);

    if (state.lastActiveDate == todayKey) {
      return state;
    }

    int nextCurrent = 1;
    if (state.lastActiveDate != null) {
      final parsed = DateTime.tryParse(state.lastActiveDate!);
      if (parsed != null) {
        final todayNorm = DateTime(today.year, today.month, today.day);
        final lastNorm = DateTime(parsed.year, parsed.month, parsed.day);
        final diff = todayNorm.difference(lastNorm).inDays;
        if (diff == 1) {
          nextCurrent = state.currentStreak + 1;
        }
      }
    }

    final nextLongest =
        nextCurrent > state.longestStreak ? nextCurrent : state.longestStreak;

    await prefs.setInt(_kCurrent, nextCurrent);
    await prefs.setInt(_kLongest, nextLongest);
    await prefs.setString(_kLastActive, todayKey);
    await prefs.setString(_kLastRefill, state.lastFreezeRefillMonth);

    return state.copyWith(
      currentStreak: nextCurrent,
      longestStreak: nextLongest,
      lastActiveDate: todayKey,
    );
  }

  Future<void> restoreFromJson(
    SharedPreferences prefs,
    Map<String, dynamic> json,
  ) async {
    await prefs.setInt(_kCurrent, (json['currentStreak'] as int?) ?? 0);
    await prefs.setInt(_kLongest, (json['longestStreak'] as int?) ?? 0);
    await prefs.setInt(
      _kFreezes,
      (json['freezesRemaining'] as int?) ?? StreakState.maxMonthlyFreezes,
    );
    final lastActive = json['lastActiveDate'] as String?;
    if (lastActive != null) {
      await prefs.setString(_kLastActive, lastActive);
    } else {
      await prefs.remove(_kLastActive);
    }
    await prefs.setString(
      _kLastRefill,
      (json['lastFreezeRefillMonth'] as String?) ?? monthKey(DateTime.now()),
    );
  }

  Future<void> reset(SharedPreferences prefs) async {
    await prefs.setInt(_kCurrent, 0);
    await prefs.setInt(_kLongest, 0);
    await prefs.setInt(_kFreezes, StreakState.maxMonthlyFreezes);
    await prefs.remove(_kLastActive);
    await prefs.setString(_kLastRefill, monthKey(DateTime.now()));
  }
}
