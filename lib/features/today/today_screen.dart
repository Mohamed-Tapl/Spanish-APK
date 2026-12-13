import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/progress_ring.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/core/widgets/tts_playback_bar.dart';
import 'package:solara/features/commute/commute_mode_screen.dart';
import 'package:solara/features/today/daily_study_screen.dart';
import 'package:solara/features/today/mastery_quiz_screen.dart';
import 'package:solara/features/today/srs_review_screen.dart';
import 'package:solara/features/today/today_providers.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '¡Buenos días!';
    if (hour < 19) return '¡Buenas tardes!';
    return '¡Buenas noches!';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.solaraColors;
    final dashboardAsync = ref.watch(todayDashboardProvider);
    final streakAsync = ref.watch(streakProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.accent,
          onRefresh: () async {
            ref.read(progressRevisionProvider.notifier).state++;
            await ref.read(streakProvider.notifier).refresh();
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              // Header: Greeting + Streak & Monthly Freeze badge
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: SolaraTypography.latin(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '100% offline Spanish mastery · ${settings.ttsAccent}',
                          style: SolaraTypography.latin(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  streakAsync.when(
                    data: (streak) => Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: palette.amber.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: palette.amber.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 17,
                                color: palette.amber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${streak.currentStreak}d',
                                style: SolaraTypography.latin(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: palette.amber,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Tooltip(
                          message:
                              'Monthly Streak Freezes (${streak.freezesRemaining}/2 left)',
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: palette.masculine.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: palette.masculine.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.ac_unit_rounded,
                                  size: 15,
                                  color: palette.masculine,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${streak.freezesRemaining}',
                                  style: SolaraTypography.latin(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.masculine,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Freeze consumed banner if applicable
              streakAsync.maybeWhen(
                data: (s) {
                  if (!s.freezeUsedNotice) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SolaraCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      borderColor: palette.masculine.withValues(alpha: 0.5),
                      backgroundColor:
                          palette.masculine.withValues(alpha: 0.08),
                      child: Row(
                        children: [
                          Icon(Icons.shield_rounded,
                              color: palette.masculine, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Streak Freeze protected your ${s.currentStreak}-day streak! (${s.freezesRemaining}/2 monthly freezes left)',
                              style: SolaraTypography.latin(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),

              const MissingVoiceNotice(),

              // Main Dashboard Body
              dashboardAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => SolaraCard(
                  child: Text('Error loading today dashboard: $err'),
                ),
                data: (data) {
                  final mission = data.mission;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Daily Vocabulary Mission Card
                      SolaraCard(
                        padding: const EdgeInsets.all(20),
                        borderColor: mission.isCompleted
                            ? palette.mastery.withValues(alpha: 0.5)
                            : palette.accent.withValues(alpha: 0.45),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ProgressRing(
                                  progress: mission.progressRatio,
                                  size: 68,
                                  strokeWidth: 7,
                                  color: mission.isCompleted
                                      ? palette.mastery
                                      : palette.accent,
                                  center: Text(
                                    '${mission.passedCount}/${mission.totalCount}',
                                    style: SolaraTypography.latin(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (mission.isCompleted
                                                  ? palette.mastery
                                                  : palette.accent)
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          mission.isCompleted
                                              ? 'MISSION COMPLETE'
                                              : 'DAILY VOCABULARY MISSION',
                                          style: SolaraTypography.latin(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: mission.isCompleted
                                                ? palette.mastery
                                                : palette.accent,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        mission.isCompleted
                                            ? 'All ${mission.totalCount} words unlocked!'
                                            : '${mission.remainingToPassCount} words left to unlock',
                                        style: SolaraTypography.latin(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Study Cards → Pass Mastery Quiz to unlock into Personal Dictionary',
                                        style: SolaraTypography.latin(
                                          fontSize: 12,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (data.retryQueueCount > 0) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.amber.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color:
                                        palette.amber.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.replay_rounded,
                                        size: 15, color: palette.amber),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '${data.retryQueueCount} word(s) in retry queue until mastered',
                                        style: SolaraTypography.latin(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: palette.amber,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: mission.words.isEmpty
                                        ? null
                                        : () {
                                            HapticFeedback.lightImpact();
                                            Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    DailyStudyScreen(
                                                  mission: mission,
                                                ),
                                              ),
                                            );
                                          },
                                    icon: const Icon(Icons.style_rounded,
                                        size: 19),
                                    label: Text(
                                      mission.isCompleted
                                          ? 'Review Today\'s Batch'
                                          : 'Study Cards (${mission.studiedCount}/${mission.totalCount})',
                                    ),
                                  ),
                                ),
                                if (!mission.isCompleted &&
                                    mission.unpassedWords.isNotEmpty) ...[
                                  const SizedBox(width: 10),
                                  OutlinedButton(
                                    onPressed: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => MasteryQuizScreen(
                                            dateKey: mission.dateKey,
                                            targetWords: mission.unpassedWords,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text('Quiz'),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Due SRS Reviews Card (SM-2 + Daily Review Cap)
                      SolaraCard(
                        padding: const EdgeInsets.all(18),
                        onTap: data.dueCards.isEmpty
                            ? null
                            : () {
                                HapticFeedback.lightImpact();
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => SrsReviewScreen(
                                      initialCards: data.dueCards,
                                    ),
                                  ),
                                );
                              },
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: palette.mastery.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.psychology_alt_rounded,
                                color: palette.mastery,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Due SRS Reviews',
                                    style: SolaraTypography.latin(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    data.dueCards.isEmpty
                                        ? (data.totalDueCount > 0
                                            ? 'Daily cap (${data.dailyReviewCap}) reached for today'
                                            : 'All caught up · ${data.reviewsDoneToday}/${data.dailyReviewCap} done today')
                                        : '${data.dueCards.length} ready now (${data.reviewsDoneToday}/${data.dailyReviewCap} daily cap)',
                                    style: SolaraTypography.latin(
                                      fontSize: 12.5,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (data.dueCards.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.mastery,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Review',
                                  style: SolaraTypography.latin(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            else
                              Icon(Icons.check_circle_rounded,
                                  color: palette.mastery, size: 22),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 3. Quick-Launch Commute Mode Hero Card
                      SolaraCard(
                        padding: const EdgeInsets.all(18),
                        borderColor: palette.masculine.withValues(alpha: 0.4),
                        backgroundColor:
                            palette.masculine.withValues(alpha: 0.07),
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CommuteModeScreen(),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color:
                                    palette.masculine.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.directions_transit_rounded,
                                color: palette.masculine,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Quick-Launch Commute Mode',
                                    style: SolaraTypography.latin(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '2-min one-handed transit swipe & flash check · audio optional',
                                    style: SolaraTypography.latin(
                                      fontSize: 12.5,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: palette.masculine,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 4. Quick Preview of Today's Batch Words
                      Text(
                        'Today\'s Vocabulary Batch',
                        style: SolaraTypography.latin(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: mission.words.map((w) {
                          final passed = mission.passedIds.contains(w.id);
                          final failed = mission.failedIds.contains(w.id);
                          final color = passed
                              ? palette.mastery
                              : failed
                                  ? palette.amber
                                  : palette.border;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: passed
                                  ? palette.mastery.withValues(alpha: 0.12)
                                  : palette.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: color),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (passed)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 5),
                                    child: Icon(Icons.check_circle,
                                        size: 14, color: palette.mastery),
                                  )
                                else if (mission.retryWordIds.contains(w.id))
                                  Padding(
                                    padding: const EdgeInsets.only(right: 5),
                                    child: Icon(Icons.replay,
                                        size: 14, color: palette.amber),
                                  ),
                                Text(
                                  w.displayWithArticle,
                                  style: SolaraTypography.latin(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
