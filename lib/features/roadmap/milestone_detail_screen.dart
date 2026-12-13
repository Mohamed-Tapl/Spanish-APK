import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/gender_badge.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/core/widgets/tap_to_peek_arabic.dart';
import 'package:solara/core/widgets/tts_playback_bar.dart';
import 'package:solara/data/models/roadmap_milestone.dart';
import 'package:solara/data/models/word_entry.dart';
import 'package:solara/data/repositories/phrasebook_repository.dart';
import 'package:solara/features/exams/boss_exam_screen.dart';
import 'package:solara/features/library/word_detail_sheet.dart';
import 'package:solara/features/phrasebook/category_detail_screen.dart';
import 'package:solara/features/phrasebook/phrasebook_tab.dart';
import 'package:solara/features/roadmap/roadmap_providers.dart';

class MilestoneDetailScreen extends ConsumerWidget {
  const MilestoneDetailScreen({
    super.key,
    required this.milestoneId,
  });

  final String milestoneId;

  String _categoryTitle(String id) {
    return PhrasebookRepository.orderedCategories
        .firstWhere(
          (c) => c.id == id,
          orElse: () => (id: id, title: id),
        )
        .title;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.solaraColors;
    final milestonesAsync = ref.watch(roadmapMilestonesProvider);

    return milestonesAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (list) {
        final ms = list.firstWhere((m) => m.id == milestoneId);
        return Scaffold(
          appBar: AppBar(
            title: Text('${ms.cefr} · Milestone ${ms.order}'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              children: [
                Text(
                  ms.title,
                  style: SolaraTypography.latin(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ms.subtitle,
                  style: SolaraTypography.latin(
                    fontSize: 13.5,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),

                // 1. Boss Exam Gate Card
                SolaraCard(
                  padding: const EdgeInsets.all(18),
                  borderColor: ms.bossExamPassed
                      ? palette.mastery.withValues(alpha: 0.55)
                      : palette.accent.withValues(alpha: 0.55),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            ms.bossExamPassed
                                ? Icons.verified_rounded
                                : Icons.workspace_premium_rounded,
                            color: ms.bossExamPassed
                                ? palette.mastery
                                : palette.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ms.bossExamPassed
                                  ? 'Boss Exam Passed (${ms.bestExamScore}%)'
                                  : 'Milestone Boss Exam (${ms.questionCount} Qs · ≥${ms.passingScorePercent}%)',
                              style: SolaraTypography.latin(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Exact Spanish spelling, sentence word-order reconstruction & verb conjugation blanks. Zero easy multiple-choice.',
                        style: SolaraTypography.latin(
                          fontSize: 12.5,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: ms.isUnlocked
                            ? () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        BossExamScreen(milestone: ms),
                                  ),
                                );
                              }
                            : null,
                        icon: Icon(
                          ms.isUnlocked
                              ? Icons.play_arrow_rounded
                              : Icons.lock_rounded,
                        ),
                        label: Text(
                          ms.isUnlocked
                              ? (ms.bossExamPassed
                                  ? 'Retake Boss Exam'
                                  : 'Start Boss Exam')
                              : 'Pass Previous Milestone to Unlock',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Concise Grammar Bite
                _GrammarBiteCard(milestone: ms),
                const SizedBox(height: 18),

                // 3. Two Situational Units
                Text(
                  '2 Situational Phrasebook Units',
                  style: SolaraTypography.latin(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: ms.situationalCategories.map((catId) {
                    final title = _categoryTitle(catId);
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: catId == ms.situationalCategories.first ? 8 : 0,
                        ),
                        child: SolaraCard(
                          padding: const EdgeInsets.all(14),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CategoryDetailScreen(
                                  categoryId: catId,
                                  categoryTitle: title,
                                ),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                PhrasebookTab.iconForCategory(catId),
                                color: palette.accent,
                                size: 22,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: SolaraTypography.latin(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 4. Vocabulary Set Preview
                Text(
                  'Milestone Vocabulary Set (${ms.unlockedWordsInSet}/${ms.wordIds.length} unlocked)',
                  style: SolaraTypography.latin(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                FutureBuilder<List<WordEntry>>(
                  future:
                      ref.read(wordRepositoryProvider).getWordsByIds(ms.wordIds),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final words = snap.data!;
                    return Column(
                      children: words.take(60).map((w) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SolaraCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            onTap: () => showWordDetailSheet(context, w),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        w.displayWithArticle,
                                        style: SolaraTypography.latin(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        w.english,
                                        style: SolaraTypography.latin(
                                          fontSize: 12.5,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GenderBadge(
                                  gender: w.gender,
                                  article: w.article,
                                  compact: true,
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  w.isUnlocked
                                      ? Icons.check_circle_rounded
                                      : Icons.lock_outline_rounded,
                                  size: 16,
                                  color: w.isUnlocked
                                      ? palette.mastery
                                      : palette.textMuted,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GrammarBiteCard extends ConsumerWidget {
  const _GrammarBiteCard({required this.milestone});

  final RoadmapMilestone milestone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.solaraColors;
    final g = milestone.grammarBite;

    return SolaraCard(
      padding: const EdgeInsets.all(18),
      borderColor: milestone.grammarCompleted
          ? palette.mastery.withValues(alpha: 0.45)
          : palette.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: palette.amber, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Grammar Bite: ${g.title}',
                  style: SolaraTypography.latin(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              if (milestone.grammarCompleted)
                Icon(Icons.check_circle_rounded,
                    color: palette.mastery, size: 19),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            g.summary,
            style: SolaraTypography.latin(
              fontSize: 13.5,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          for (final r in g.rules) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.rule,
                    style: SolaraTypography.latin(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.exampleEs,
                          style: SolaraTypography.latin(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: palette.accent,
                          ),
                        ),
                      ),
                      TtsPlaybackBar(textToSpeak: r.exampleEs, compact: true),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    r.exampleEn,
                    style: SolaraTypography.latin(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TapToPeekArabic(
                    arabicText: r.exampleAr,
                    compact: true,
                    fontSize: 14.5,
                    label: 'Peek Arabic example',
                  ),
                ],
              ),
            ),
          ],
          if (g.commonPitfall.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: palette.amber.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.tips_and_updates_rounded,
                      size: 18, color: palette.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      g.commonPitfall,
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
            const SizedBox(height: 12),
          ],
          if (!milestone.grammarCompleted)
            OutlinedButton.icon(
              onPressed: () async {
                HapticFeedback.lightImpact();
                await ref
                    .read(roadmapRepositoryProvider)
                    .markGrammarCompleted(milestone.id);
                ref.read(progressRevisionProvider.notifier).state++;
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('Mark Grammar Bite Studied'),
            ),
        ],
      ),
    );
  }
}
