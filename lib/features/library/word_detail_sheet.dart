import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/gender_badge.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/core/widgets/tap_to_peek_arabic.dart';
import 'package:solara/core/widgets/tts_playback_bar.dart';
import 'package:solara/data/models/word_entry.dart';
import 'package:solara/features/verbs/verb_drill_screen.dart';

/// Opens the rich Word Detail Sheet from Dictionary, Personal Dictionary, or Roadmap.
Future<void> showWordDetailSheet(BuildContext context, WordEntry word) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => WordDetailSheet(word: word),
  );
}

class WordDetailSheet extends ConsumerStatefulWidget {
  const WordDetailSheet({
    super.key,
    required this.word,
  });

  final WordEntry word;

  @override
  ConsumerState<WordDetailSheet> createState() => _WordDetailSheetState();
}

class _WordDetailSheetState extends ConsumerState<WordDetailSheet> {
  bool _showConjugations = false;
  String _selectedTense = 'present';

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final w = widget.word;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Top Badges: CEFR + POS + Gender + Lock Status
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _MetaTag(label: w.cefr, color: palette.accent),
                _MetaTag(label: w.pos, color: palette.textSecondary),
                GenderBadge(gender: w.gender, article: w.article),
                _MetaTag(
                  label: w.isUnlocked ? 'Unlocked' : 'Locked',
                  color: w.isUnlocked ? palette.mastery : palette.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Spanish Word + Phonetic
            Text(
              w.displayWithArticle,
              style: SolaraTypography.latin(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              w.phonetic,
              style: SolaraTypography.latin(
                fontSize: 15,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 14),

            // 1.0x & 0.75x TTS Buttons
            TtsPlaybackBar(textToSpeak: w.displayWithArticle),
            const SizedBox(height: 18),

            // English Translation
            SolaraCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ENGLISH',
                    style: SolaraTypography.latin(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: palette.textMuted,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    w.english,
                    style: SolaraTypography.latin(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TapToPeekArabic(
                    arabicText: w.arabic,
                    isHard: w.isHard,
                    fontSize: 19,
                  ),
                ],
              ),
            ),

            // False Friend Alert
            if (w.isFalseFriend && w.falseFriendNote != null) ...[
              const SizedBox(height: 14),
              SolaraCard(
                padding: const EdgeInsets.all(14),
                borderColor: AppColors.falseFriendPurple.withValues(alpha: 0.5),
                backgroundColor:
                    AppColors.falseFriendPurple.withValues(alpha: 0.1),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.falseFriendPurple,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FALSE FRIEND ALERT',
                            style: SolaraTypography.latin(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.falseFriendPurple,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            w.falseFriendNote!,
                            style: SolaraTypography.latin(
                              fontSize: 13.5,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),

            // Contextual Example Sentence (ES / EN / AR)
            SolaraCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'EXAMPLE IN CONTEXT',
                        style: SolaraTypography.latin(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: palette.textMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const Spacer(),
                      TtsPlaybackBar(
                        textToSpeak: w.exampleEs,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    w.exampleEs,
                    style: SolaraTypography.latin(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    w.exampleEn,
                    style: SolaraTypography.latin(
                      fontSize: 13.5,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TapToPeekArabic(
                    arabicText: w.exampleAr,
                    isHard: w.isHard,
                    fontSize: 15.5,
                    compact: true,
                    label: 'Tap to peek Arabic example',
                  ),
                ],
              ),
            ),

            // Collapsible Verb Conjugation Table + "Drill this Verb"
            if (w.isVerb) ...[
              const SizedBox(height: 14),
              SolaraCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      onTap: () => setState(
                          () => _showConjugations = !_showConjugations),
                      child: Row(
                        children: [
                          Icon(Icons.table_chart_rounded,
                              color: palette.accent, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Conjugation Table (4 Tenses)',
                              style: SolaraTypography.latin(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            _showConjugations
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            color: palette.textSecondary,
                          ),
                        ],
                      ),
                    ),
                    if (_showConjugations) ...[
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: VerbConjugations.tenseKeys.map((t) {
                            final active = _selectedTense == t;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(VerbConjugations.tenseLabel(t)),
                                selected: active,
                                onSelected: (_) =>
                                    setState(() => _selectedTense = t),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...VerbConjugations.pronounOrder.map((pron) {
                        final form =
                            w.conjugations!.byTense(_selectedTense)[pron] ?? '';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 130,
                                child: Text(
                                  pron,
                                  style: SolaraTypography.latin(
                                    fontSize: 13,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  form,
                                  style: SolaraTypography.latin(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => VerbDrillScreen(focusedVerb: w),
                          ),
                        );
                      },
                      icon: const Icon(Icons.bolt_rounded),
                      label: const Text('Drill this Verb'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: SolaraTypography.latin(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
