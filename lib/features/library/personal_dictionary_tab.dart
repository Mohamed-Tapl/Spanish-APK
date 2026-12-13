import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/gender_badge.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/data/models/personal_word.dart';
import 'package:solara/features/library/cram_quiz_screen.dart';
import 'package:solara/features/library/library_providers.dart';
import 'package:solara/features/library/word_detail_sheet.dart';

/// Personal Dictionary Sub-Tab: unlocked words, SRS stage, accuracy %, next review date,
/// bookmark filter, and Custom Cram Quiz launcher.
class PersonalDictionaryTab extends ConsumerWidget {
  const PersonalDictionaryTab({super.key});

  Future<void> _launchCramMenu(
    BuildContext context,
    WidgetRef ref,
    List<PersonalWord> allUnlocked,
  ) async {
    if (allUnlocked.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Pass a Daily Vocabulary Mission quiz first to unlock words!'),
        ),
      );
      return;
    }

    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) {
        final palette = ctx.solaraColors;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Custom Cram Quiz',
                style: SolaraTypography.latin(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose which unlocked words to cram right now:',
                style: SolaraTypography.latin(
                  fontSize: 13,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(ctx, 'all'),
                icon: const Icon(Icons.all_inclusive_rounded),
                label: Text('All Unlocked (${allUnlocked.length})'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(ctx, 'starred'),
                icon: const Icon(Icons.star_rounded),
                label: const Text('Starred / Bookmarked Only'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(ctx, 'weak'),
                icon: const Icon(Icons.fitness_center_rounded),
                label: const Text('Learning & Low-Accuracy Words'),
              ),
            ],
          ),
        );
      },
    );

    if (choice == null || !context.mounted) return;
    final repo = ref.read(srsRepositoryProvider);
    final List<PersonalWord> pool = switch (choice) {
      'starred' => await repo.getCramPool(starredOnly: true),
      'weak' => await repo.getCramPool(weakOnly: true),
      _ => await repo.getCramPool(),
    };
    if (!context.mounted) return;
    if (pool.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No words matched that cram filter yet.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CramQuizScreen(
          pool: pool,
          title: choice == 'starred'
              ? 'Starred Cram'
              : choice == 'weak'
                  ? 'Weak Words Cram'
                  : 'Custom Cram Quiz',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.solaraColors;
    final stageFilter = ref.watch(personalStageFilterProvider);
    final starredOnly = ref.watch(personalStarredOnlyProvider);
    final personalAsync = ref.watch(personalDictionaryProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) =>
                      ref.read(personalQueryProvider.notifier).state = v,
                  decoration: const InputDecoration(
                    hintText: 'Filter personal words...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              personalAsync.maybeWhen(
                data: (list) => ElevatedButton.icon(
                  onPressed: () => _launchCramMenu(context, ref, list),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: const Text('Cram'),
                ),
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  avatar: Icon(
                    starredOnly ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 16,
                    color: palette.amber,
                  ),
                  label: const Text('Starred'),
                  selected: starredOnly,
                  onSelected: (v) =>
                      ref.read(personalStarredOnlyProvider.notifier).state = v,
                ),
              ),
              for (final stage in SrsStage.values) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(stage.label),
                    selected: stageFilter == stage,
                    onSelected: (sel) => ref
                        .read(personalStageFilterProvider.notifier)
                        .state = sel ? stage : null,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: personalAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (words) {
              if (words.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(28),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bookmarks_outlined,
                            size: 48, color: palette.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          'Your Personal Dictionary is waiting',
                          style: SolaraTypography.latin(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Pass Daily Vocabulary Mission quizzes in the Today tab to unlock words here.',
                          textAlign: TextAlign.center,
                          style: SolaraTypography.latin(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                itemCount: words.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final item = words[idx];
                  final w = item.word;
                  final acc = item.accuracyPercent.round();
                  final stageColor = switch (item.srsStage) {
                    SrsStage.mastered => palette.mastery,
                    SrsStage.reviewing => palette.masculine,
                    SrsStage.learning => palette.amber,
                    SrsStage.newCard => palette.textSecondary,
                  };

                  return SolaraCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    onTap: () => showWordDetailSheet(context, w),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      w.displayWithArticle,
                                      style: SolaraTypography.latin(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GenderBadge(
                                    gender: w.gender,
                                    article: w.article,
                                    compact: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                w.english,
                                style: SolaraTypography.latin(
                                  fontSize: 13.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 10,
                                children: [
                                  Text(
                                    item.srsStage.label,
                                    style: SolaraTypography.latin(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: stageColor,
                                    ),
                                  ),
                                  Text(
                                    '$acc% accuracy',
                                    style: SolaraTypography.latin(
                                      fontSize: 11.5,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                  Text(
                                    'Next: ${item.nextReviewDate}',
                                    style: SolaraTypography.latin(
                                      fontSize: 11.5,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            item.isStarred
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: item.isStarred
                                ? palette.amber
                                : palette.textMuted,
                          ),
                          onPressed: () async {
                            HapticFeedback.selectionClick();
                            await ref
                                .read(srsRepositoryProvider)
                                .toggleStarred(w.id, item.isStarred);
                            ref.read(progressRevisionProvider.notifier).state++;
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
