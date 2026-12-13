import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/activity_heatmap.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/data/models/app_settings.dart';
import 'package:solara/features/roadmap/roadmap_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final backupSvc = ref.read(backupServiceProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final settings = ref.read(settingsProvider);

    try {
      await backupSvc.exportAndShareFile(prefs: prefs, settings: settings);
    } catch (e) {
      if (!context.mounted) return;
      final jsonStr = await backupSvc.exportBackupJsonString(
        prefs: prefs,
        settings: settings,
      );
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Backup JSON copied to clipboard ($e)'),
        ),
      );
    }
  }

  Future<void> _copyBackupJson(BuildContext context, WidgetRef ref) async {
    final backupSvc = ref.read(backupServiceProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final settings = ref.read(settingsProvider);
    final jsonStr = await backupSvc.exportBackupJsonString(
      prefs: prefs,
      settings: settings,
    );
    await Clipboard.setData(ClipboardData(text: jsonStr));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Full progress JSON copied to clipboard.'),
      ),
    );
  }

  Future<void> _restoreFromFile(BuildContext context, WidgetRef ref) async {
    final backupSvc = ref.read(backupServiceProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    try {
      final summary = await backupSvc.pickAndRestoreBackup(
        prefs: prefs,
        onSettingsRestored: (restored) =>
            ref.read(settingsProvider.notifier).applyRestoredSettings(restored),
      );
      if (summary == null) return;
      await ref.read(streakProvider.notifier).refresh();
      ref.read(progressRevisionProvider.notifier).state++;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Restored ${summary.personalWordsRestored} words & ${summary.activityDaysRestored} activity days.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restore failed: $e')),
      );
    }
  }

  Future<void> _restoreFromPastedJson(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final ctrl = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Paste Backup JSON'),
        content: TextField(
          controller: ctrl,
          maxLines: 7,
          decoration: const InputDecoration(
            hintText: '{"app": "Solara", ...}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (submitted == null || submitted.isEmpty) return;

    try {
      final summary = await ref.read(backupServiceProvider).restoreFromJsonString(
            jsonText: submitted,
            prefs: ref.read(sharedPreferencesProvider),
            onSettingsRestored: (s) =>
                ref.read(settingsProvider.notifier).applyRestoredSettings(s),
          );
      await ref.read(streakProvider.notifier).refresh();
      ref.read(progressRevisionProvider.notifier).state++;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Restored ${summary.personalWordsRestored} personal words!',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid backup JSON: $e')),
      );
    }
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All Progress?'),
        content: const Text(
          'This clears your Personal Dictionary, SRS history, streaks, and heatmap. The 3,000-word dictionary and phrasebook stay intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.feminineRose,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset Progress'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref
        .read(backupServiceProvider)
        .resetAllUserProgress(ref.read(sharedPreferencesProvider));
    await ref.read(streakProvider.notifier).refresh();
    ref.read(progressRevisionProvider.notifier).state++;
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Progress reset cleanly.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.solaraColors;
    final settings = ref.watch(settingsProvider);
    final settingsCtrl = ref.read(settingsProvider.notifier);
    final analyticsAsync = ref.watch(profileAnalyticsProvider);
    final streakAsync = ref.watch(streakProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Text(
              'Profile & Settings',
              style: SolaraTypography.latin(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            // Analytics + 16-Week Heatmap
            analyticsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SolaraCard(child: Text('Error: $e')),
              data: (analytics) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 16-Week Activity Heatmap
                    SolaraCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.grid_view_rounded,
                                  size: 18, color: palette.accent),
                              const SizedBox(width: 8),
                              Text(
                                '16-Week Activity Heatmap',
                                style: SolaraTypography.latin(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ActivityHeatmap(days: analytics.heatmapDays),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // KPI Grid
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: 'Personal Dict',
                            value: '${analytics.personalCount}',
                            sub: 'of ${analytics.totalWords}',
                            color: palette.accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: 'Mastered',
                            value: '${analytics.masteredCount}',
                            sub: 'SRS stage',
                            color: palette.mastery,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: 'Retention',
                            value: '${analytics.retentionRatePercent.round()}%',
                            sub: 'accuracy',
                            color: palette.amber,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Per-CEFR Completion Bars
                    SolaraCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CEFR Vocabulary Mastery',
                            style: SolaraTypography.latin(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final lvl in ['A1', 'A2', 'B1', 'B2']) ...[
                            Builder(
                              builder: (_) {
                                final total =
                                    analytics.cefrTotalCounts[lvl] ?? 0;
                                final unlocked =
                                    analytics.cefrUnlockedCounts[lvl] ?? 0;
                                final ratio = total == 0
                                    ? 0.0
                                    : (unlocked / total).clamp(0.0, 1.0);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            lvl,
                                            style: SolaraTypography.latin(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            '$unlocked / $total',
                                            style: SolaraTypography.latin(
                                              fontSize: 12,
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: LinearProgressIndicator(
                                          value: ratio,
                                          minHeight: 7,
                                          backgroundColor:
                                              palette.surfaceElevated,
                                          color: palette.mastery,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Learning Preferences Section
            Text(
              'Learning Settings',
              style: SolaraTypography.latin(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            SolaraCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily New Word Goal (${settings.dailyWordGoal}/day)',
                    style: SolaraTypography.latin(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: AppSettings.allowedDailyWordGoals.map((goal) {
                      return ChoiceChip(
                        label: Text('$goal'),
                        selected: settings.dailyWordGoal == goal,
                        onSelected: (_) {
                          settingsCtrl.setDailyWordGoal(goal);
                          ref.read(progressRevisionProvider.notifier).state++;
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Daily SRS Review Cap (${settings.dailyReviewCap}/day)',
                    style: SolaraTypography.latin(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: AppSettings.allowedDailyReviewCaps.map((cap) {
                      return ChoiceChip(
                        label: Text('$cap'),
                        selected: settings.dailyReviewCap == cap,
                        onSelected: (_) {
                          settingsCtrl.setDailyReviewCap(cap);
                          ref.read(progressRevisionProvider.notifier).state++;
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Arabic Translation Mode',
                    style: SolaraTypography.latin(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<ArabicDisplayMode>(
                    value: settings.arabicDisplayMode,
                    decoration: const InputDecoration(),
                    items: ArabicDisplayMode.values
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(m.label),
                          ),
                        )
                        .toList(),
                    onChanged: (mode) {
                      if (mode != null) {
                        settingsCtrl.setArabicDisplayMode(mode);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Spanish TTS Accent',
                    style: SolaraTypography.latin(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('es-ES (Spain)'),
                        selected: settings.ttsAccent == 'es-ES',
                        onSelected: (_) => settingsCtrl.setTtsAccent('es-ES'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('es-MX (Mexico)'),
                        selected: settings.ttsAccent == 'es-MX',
                        onSelected: (_) => settingsCtrl.setTtsAccent('es-MX'),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Test Spanish voice',
                        icon: Icon(Icons.volume_up_rounded,
                            color: palette.accent),
                        onPressed: () {
                          ref
                              .read(ttsControllerProvider.notifier)
                              .speakNormal('¡Hola! Bienvenido a Solara.');
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dark Mode',
                              style: SolaraTypography.latin(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                            Text(
                              'Deep Obsidian default or Warm Alabaster light',
                              style: SolaraTypography.latin(
                                fontSize: 12,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settings.isDarkMode,
                        activeThumbColor: palette.accent,
                        onChanged: settingsCtrl.setDarkMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Monthly Streak Freeze',
                              style: SolaraTypography.latin(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                            streakAsync.when(
                              data: (s) => Text(
                                '${s.freezesRemaining}/2 free freezes left this month · Best: ${s.longestStreak}d',
                                style: SolaraTypography.latin(
                                  fontSize: 12,
                                  color: palette.textSecondary,
                                ),
                              ),
                              loading: () => const SizedBox.shrink(),
                              error: (_, __) => const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settings.streakFreezeEnabled,
                        activeThumbColor: palette.masculine,
                        onChanged: settingsCtrl.setStreakFreezeEnabled,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Backup & Restore + Reset
            Text(
              'Offline Backup & Data',
              style: SolaraTypography.latin(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            SolaraCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Export your Personal Dictionary, SRS states, streaks, and heatmap to a local JSON file before updating or reinstalling the APK.',
                    style: SolaraTypography.latin(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _exportBackup(context, ref),
                          icon: const Icon(Icons.upload_file_rounded, size: 18),
                          label: const Text('Export JSON'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _restoreFromFile(context, ref),
                          icon:
                              const Icon(Icons.download_rounded, size: 18),
                          label: const Text('Import File'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () => _copyBackupJson(context, ref),
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Copy JSON'),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () => _restoreFromPastedJson(context, ref),
                          icon: const Icon(Icons.paste_rounded, size: 16),
                          label: const Text('Paste JSON'),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => _confirmReset(context, ref),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.feminineRose,
                      side: BorderSide(
                        color: AppColors.feminineRose.withValues(alpha: 0.5),
                      ),
                    ),
                    icon: const Icon(Icons.delete_forever_rounded),
                    label: const Text('Reset User Progress'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
  });

  final String label;
  final String value;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    return SolaraCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: SolaraTypography.latin(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: SolaraTypography.latin(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            sub,
            style: SolaraTypography.latin(
              fontSize: 11,
              color: palette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
