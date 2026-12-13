import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/data/models/roadmap_milestone.dart';
import 'package:solara/features/roadmap/milestone_detail_screen.dart';
import 'package:solara/features/roadmap/roadmap_providers.dart';
import 'package:solara/features/verbs/verb_drill_screen.dart';

/// Visual Vertical Mastery Path across A1 -> A2 -> B1 -> B2 + Standalone Verb Drill.
class RoadmapScreen extends ConsumerWidget {
  const RoadmapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.solaraColors;
    final milestonesAsync = ref.watch(roadmapMilestonesProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Text(
              'Mastery Roadmap',
              style: SolaraTypography.latin(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'A1 → A2 → B1 → B2 structured fluency path & Boss Exams',
              style: SolaraTypography.latin(
                fontSize: 13,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 14),

            // Standalone Verb Conjugation Drill Hero Card
            SolaraCard(
              padding: const EdgeInsets.all(16),
              borderColor: palette.amber.withValues(alpha: 0.45),
              backgroundColor: palette.amber.withValues(alpha: 0.08),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const VerbDrillScreen(),
                  ),
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: palette.amber.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.bolt_rounded,
                        color: palette.amber, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verb Conjugation Drill',
                          style: SolaraTypography.latin(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          'Rapid-fire Present, Preterite, Imperfect & Future practice',
                          style: SolaraTypography.latin(
                            fontSize: 12.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 16, color: palette.amber),
                ],
              ),
            ),
            const SizedBox(height: 18),

            milestonesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SolaraCard(child: Text('Error: $e')),
              data: (milestones) {
                String? lastCefr;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < milestones.length; i++) ...[
                      if (milestones[i].cefr != lastCefr) ...[
                        Builder(
                          builder: (_) {
                            lastCefr = milestones[i].cefr;
                            return Padding(
                              padding: EdgeInsets.only(
                                top: i == 0 ? 0 : 12,
                                bottom: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.accent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'CEFR ${milestones[i].cefr}',
                                      style: SolaraTypography.latin(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Divider(color: palette.border),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                      _MilestoneNodeTile(
                        milestone: milestones[i],
                        isLast: i == milestones.length - 1,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MilestoneDetailScreen(
                                milestoneId: milestones[i].id,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MilestoneNodeTile extends StatelessWidget {
  const _MilestoneNodeTile({
    required this.milestone,
    required this.isLast,
    required this.onTap,
  });

  final RoadmapMilestone milestone;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final bool passed = milestone.bossExamPassed as bool;
    final bool unlocked = milestone.isUnlocked as bool;
    final Color nodeColor = passed
        ? palette.mastery
        : unlocked
            ? palette.accent
            : palette.textMuted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Vertical timeline rail
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: nodeColor.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(color: nodeColor, width: 2),
                  ),
                  child: Icon(
                    passed
                        ? Icons.check_rounded
                        : unlocked
                            ? Icons.explore_rounded
                            : Icons.lock_rounded,
                    size: 14,
                    color: nodeColor,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: unlocked
                          ? nodeColor.withValues(alpha: 0.45)
                          : palette.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: SolaraCard(
                padding: const EdgeInsets.all(16),
                borderColor: unlocked
                    ? nodeColor.withValues(alpha: 0.45)
                    : palette.border,
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'MILESTONE ${milestone.order}',
                          style: SolaraTypography.latin(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: nodeColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const Spacer(),
                        if (passed)
                          Text(
                            'Boss ${milestone.bestExamScore}%',
                            style: SolaraTypography.latin(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: palette.mastery,
                            ),
                          )
                        else if (!unlocked)
                          Text(
                            'Locked',
                            style: SolaraTypography.latin(
                              fontSize: 11.5,
                              color: palette.textMuted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      milestone.title,
                      style: SolaraTypography.latin(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      milestone.subtitle,
                      style: SolaraTypography.latin(
                        fontSize: 12.5,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: milestone.completionRatio,
                        minHeight: 5,
                        backgroundColor: palette.surfaceElevated,
                        color: nodeColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${milestone.unlockedWordsInSet}/${milestone.wordIds.length} words · 2 units · 1 grammar bite · Boss Exam',
                      style: SolaraTypography.latin(
                        fontSize: 11,
                        color: palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
