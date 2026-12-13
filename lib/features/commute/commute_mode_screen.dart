import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/gender_badge.dart';
import 'package:solara/core/widgets/progress_ring.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/core/widgets/swipe_deck_card.dart';
import 'package:solara/core/widgets/tap_to_peek_arabic.dart';
import 'package:solara/core/widgets/tts_playback_bar.dart';
import 'package:solara/data/models/personal_word.dart';

/// Dedicated 2-Minute One-Handed Commute Mode:
/// - 100% offline, audio-optional, thumb-reachable bottom controls.
/// - Smooth Tinder-style swipe cards (Right = Know it, Left = Review again)
///   + rapid 1-tap flash checks drawing from Personal Dictionary & active Roadmap words.
class CommuteModeScreen extends ConsumerStatefulWidget {
  const CommuteModeScreen({super.key});

  @override
  ConsumerState<CommuteModeScreen> createState() => _CommuteModeScreenState();
}

class _CommuteModeScreenState extends ConsumerState<CommuteModeScreen> {
  static const int _sessionSeconds = 120;

  List<PersonalWord> _deck = [];
  bool _loading = true;
  int _index = 0;
  bool _showAnswer = false;
  int _remainingSeconds = _sessionSeconds;
  Timer? _timer;
  int _knownCount = 0;
  int _reviewAgainCount = 0;
  bool _finished = false;
  List<String> _flashOptions = [];

  @override
  void initState() {
    super.initState();
    _initDeck();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initDeck() async {
    final deck = await ref.read(srsRepositoryProvider).getCommuteDeck(limit: 24);
    if (!mounted) return;
    setState(() {
      _deck = deck;
      _loading = false;
    });
    _prepareFlashOptions();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        t.cancel();
        _finishSession();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _prepareFlashOptions() {
    if (_deck.isEmpty || _index >= _deck.length) return;
    final current = _deck[_index];
    final rng = Random(_index + 17);
    final others = _deck
        .where((e) => e.word.id != current.word.id)
        .map((e) => e.word.english)
        .toList()
      ..shuffle(rng);
    final opts = <String>[
      current.word.english,
      ...others.take(2),
    ]..shuffle(rng);
    _flashOptions = opts;
  }

  bool get _isFlashCheckMode => _index % 3 == 2 && _flashOptions.length >= 2;

  Future<void> _handleDecision(bool knowIt) async {
    if (_finished || _index >= _deck.length) return;
    final current = _deck[_index];

    if (knowIt) {
      HapticFeedback.mediumImpact();
      _knownCount++;
    } else {
      HapticFeedback.lightImpact();
      _reviewAgainCount++;
    }

    // Update SRS if card is in personal dictionary
    if (current.unlockedAt.isNotEmpty) {
      await ref.read(srsRepositoryProvider).recordReview(
            card: current,
            quality: knowIt ? 4 : 1,
          );
    }

    if (!mounted) return;
    if (_index + 1 >= _deck.length) {
      await _finishSession();
    } else {
      setState(() {
        _index++;
        _showAnswer = false;
      });
      _prepareFlashOptions();
    }
  }

  Future<void> _finishSession() async {
    _timer?.cancel();
    if (_finished) return;
    final total = _knownCount + _reviewAgainCount;
    if (total > 0) {
      await ref.read(srsRepositoryProvider).logCommuteSession(
            cardsReviewed: total,
            minutesSpent: ((_sessionSeconds - _remainingSeconds) / 60).ceil(),
          );
      await ref.read(streakProvider.notifier).recordTodayActivity();
      ref.read(progressRevisionProvider.notifier).state++;
    }
    if (mounted) {
      setState(() => _finished = true);
    }
  }

  String _formatClock(int sec) {
    final m = (sec ~/ 60).toString();
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final audioOn =
        ref.watch(settingsProvider.select((s) => s.commuteAudioEnabled));

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_finished || _deck.isEmpty) {
      final total = _knownCount + _reviewAgainCount;
      return Scaffold(
        appBar: AppBar(title: const Text('Commute Recap')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SolaraCard(
                  padding: const EdgeInsets.all(24),
                  borderColor: palette.masculine,
                  child: Column(
                    children: [
                      Icon(Icons.directions_transit_filled_rounded,
                          size: 56, color: palette.masculine),
                      const SizedBox(height: 12),
                      Text(
                        'Transit Sprint Complete!',
                        style: SolaraTypography.latin(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$total cards reviewed · $_knownCount known · $_reviewAgainCount flagged for review',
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
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = _deck[_index];
    final w = current.word;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Commute Mode'),
        actions: [
          IconButton(
            tooltip: audioOn ? 'Mute audio' : 'Enable audio',
            icon: Icon(
              audioOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: audioOn ? palette.accent : palette.textMuted,
            ),
            onPressed: () {
              ref
                  .read(settingsProvider.notifier)
                  .setCommuteAudioEnabled(!audioOn);
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: ProgressRing(
                progress: _remainingSeconds / _sessionSeconds,
                size: 40,
                strokeWidth: 4,
                color: palette.masculine,
                center: Text(
                  _formatClock(_remainingSeconds),
                  style: SolaraTypography.latin(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Card ${_index + 1} of ${_deck.length}',
                    style: SolaraTypography.latin(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textSecondary,
                    ),
                  ),
                  Text(
                    audioOn ? 'Audio Optional · On' : 'Silent Mode',
                    style: SolaraTypography.latin(
                      fontSize: 12,
                      color: palette.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Swipeable Card Stack
              Expanded(
                child: SwipeDeckCard(
                  onSwipeRight: () => _handleDecision(true),
                  onSwipeLeft: () => _handleDecision(false),
                  child: SolaraCard(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                _isFlashCheckMode
                                    ? '1-TAP FLASH CHECK'
                                    : 'SWIPE LEFT / RIGHT · ${w.cefr}',
                                style: SolaraTypography.latin(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: palette.masculine,
                                ),
                              ),
                            ),
                            const Spacer(),
                            GenderBadge(gender: w.gender, article: w.article),
                          ],
                        ),
                        Column(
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
                                fontSize: 14,
                                color: palette.textSecondary,
                              ),
                            ),
                            if (audioOn) ...[
                              const SizedBox(height: 14),
                              TtsPlaybackBar(
                                textToSpeak: w.displayWithArticle,
                                compact: true,
                              ),
                            ],
                          ],
                        ),
                        if (_isFlashCheckMode)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final opt in _flashOptions) ...[
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: OutlinedButton(
                                    onPressed: () {
                                      _handleDecision(opt == w.english);
                                    },
                                    child: Text(opt),
                                  ),
                                ),
                              ],
                            ],
                          )
                        else if (_showAnswer)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.english,
                                style: SolaraTypography.latin(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: palette.accent,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TapToPeekArabic(
                                arabicText: w.arabic,
                                isHard: w.isHard,
                                fontSize: 16,
                                compact: true,
                              ),
                            ],
                          )
                        else
                          Center(
                            child: TextButton.icon(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                setState(() => _showAnswer = true);
                              },
                              icon: const Icon(Icons.visibility_outlined),
                              label: const Text('Tap to reveal meaning'),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Thumb-reachable bottom one-handed controls
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _handleDecision(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.amber,
                        side: BorderSide(
                            color: palette.amber.withValues(alpha: 0.6)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Review Again'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleDecision(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.mastery,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Know It'),
                    ),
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
