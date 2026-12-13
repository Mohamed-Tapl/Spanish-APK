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
import 'package:solara/data/models/personal_word.dart';

/// SM-2 Spaced Repetition Review Session with live interval previews.
class SrsReviewScreen extends ConsumerStatefulWidget {
  const SrsReviewScreen({
    super.key,
    required this.initialCards,
  });

  final List<PersonalWord> initialCards;

  @override
  ConsumerState<SrsReviewScreen> createState() => _SrsReviewScreenState();
}

class _SrsReviewScreenState extends ConsumerState<SrsReviewScreen> {
  late final List<PersonalWord> _queue;
  int _index = 0;
  bool _revealed = false;
  int _reviewedCount = 0;
  int _correctCount = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _queue = List<PersonalWord>.from(widget.initialCards);
  }

  Future<void> _rate(int quality) async {
    final card = _queue[_index];
    if (quality >= 3) {
      HapticFeedback.mediumImpact();
      _correctCount++;
    } else {
      HapticFeedback.lightImpact();
    }
    _reviewedCount++;

    await ref.read(srsRepositoryProvider).recordReview(
          card: card,
          quality: quality,
        );
    await ref.read(streakProvider.notifier).recordTodayActivity();
    ref.read(progressRevisionProvider.notifier).state++;

    if (!mounted) return;
    if (_index + 1 >= _queue.length) {
      setState(() => _completed = true);
    } else {
      setState(() {
        _index++;
        _revealed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final srs = ref.read(srsServiceProvider);

    if (_completed || _queue.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('SRS Reviews Complete')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SolaraCard(
                  padding: const EdgeInsets.all(24),
                  borderColor: palette.mastery,
                  child: Column(
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                          size: 56, color: palette.mastery),
                      const SizedBox(height: 12),
                      Text(
                        'Session Complete!',
                        style: SolaraTypography.latin(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Reviewed $_reviewedCount cards · $_correctCount recalled cleanly.',
                        textAlign: TextAlign.center,
                        style: SolaraTypography.latin(
                          fontSize: 14,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Today'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = _queue[_index];
    final w = current.word;

    return Scaffold(
      appBar: AppBar(
        title: Text('SRS Review (${_index + 1}/${_queue.length})'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _queue.length,
                  minHeight: 6,
                  backgroundColor: palette.surfaceElevated,
                  color: palette.mastery,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: SolaraCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: palette.surfaceElevated,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${w.cefr} · ${current.srsStage.label}',
                              style: SolaraTypography.latin(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          GenderBadge(gender: w.gender, article: w.article),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              w.displayWithArticle,
                              textAlign: TextAlign.center,
                              style: SolaraTypography.latin(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              w.phonetic,
                              style: SolaraTypography.latin(
                                fontSize: 14.5,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TtsPlaybackBar(textToSpeak: w.displayWithArticle),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_revealed)
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Divider(color: palette.border),
                                const SizedBox(height: 12),
                                Text(
                                  w.english,
                                  style: SolaraTypography.latin(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: palette.accent,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TapToPeekArabic(
                                  arabicText: w.arabic,
                                  isHard: w.isHard,
                                  fontSize: 18,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  w.exampleEs,
                                  style: SolaraTypography.latin(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  w.exampleEn,
                                  style: SolaraTypography.latin(
                                    fontSize: 13,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!_revealed)
                ElevatedButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() => _revealed = true);
                  },
                  child: const Text('Show Answer'),
                )
              else
                Row(
                  children: [
                    _RatingBtn(
                      label: 'Again',
                      sub: srs.previewIntervalLabel(word: current, quality: 1),
                      color: AppColors.feminineRose,
                      onTap: () => _rate(1),
                    ),
                    const SizedBox(width: 8),
                    _RatingBtn(
                      label: 'Hard',
                      sub: srs.previewIntervalLabel(word: current, quality: 3),
                      color: palette.amber,
                      onTap: () => _rate(3),
                    ),
                    const SizedBox(width: 8),
                    _RatingBtn(
                      label: 'Good',
                      sub: srs.previewIntervalLabel(word: current, quality: 4),
                      color: palette.mastery,
                      onTap: () => _rate(4),
                    ),
                    const SizedBox(width: 8),
                    _RatingBtn(
                      label: 'Easy',
                      sub: srs.previewIntervalLabel(word: current, quality: 5),
                      color: palette.masculine,
                      onTap: () => _rate(5),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingBtn extends StatelessWidget {
  const _RatingBtn({
    required this.label,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String sub;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: SolaraTypography.latin(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: SolaraTypography.latin(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
