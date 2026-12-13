import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/core/widgets/spanish_accent_bar.dart';
import 'package:solara/core/widgets/tts_playback_bar.dart';
import 'package:solara/data/models/personal_word.dart';
import 'package:solara/data/models/word_entry.dart';

/// Custom Cram Quiz launched from Personal Dictionary.
class CramQuizScreen extends ConsumerStatefulWidget {
  const CramQuizScreen({
    super.key,
    required this.pool,
    required this.title,
  });

  final List<PersonalWord> pool;
  final String title;

  @override
  ConsumerState<CramQuizScreen> createState() => _CramQuizScreenState();
}

class _CramQuizScreenState extends ConsumerState<CramQuizScreen> {
  late final List<PersonalWord> _questions;
  int _index = 0;
  int _correct = 0;
  bool _answered = false;
  bool _lastCorrect = false;
  bool _finished = false;
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    final copy = List<PersonalWord>.from(widget.pool)..shuffle(Random());
    _questions = copy.take(15).toList();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_answered || _questions.isEmpty) return;
    final current = _questions[_index];
    final typed = _ctrl.text.trim().toLowerCase();
    final expected = current.word.spanish.toLowerCase();
    final expectedArt = current.word.displayWithArticle.toLowerCase();
    final ok = typed == expected ||
        typed == expectedArt ||
        normalizeSpanishText(typed) == normalizeSpanishText(expected);

    if (ok) {
      HapticFeedback.mediumImpact();
      _correct++;
    } else {
      HapticFeedback.lightImpact();
    }

    await ref.read(srsRepositoryProvider).recordReview(
          card: current,
          quality: ok ? 4 : 2,
        );
    ref.read(progressRevisionProvider.notifier).state++;

    if (!mounted) return;
    setState(() {
      _answered = true;
      _lastCorrect = ok;
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      setState(() => _finished = true);
    } else {
      _ctrl.clear();
      setState(() {
        _index++;
        _answered = false;
        _lastCorrect = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(
          child: Text('Unlock some words first to start a Cram Quiz.'),
        ),
      );
    }

    if (_finished) {
      final pct = ((_correct / _questions.length) * 100).round();
      return Scaffold(
        appBar: AppBar(title: const Text('Cram Quiz Summary')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SolaraCard(
                  padding: const EdgeInsets.all(24),
                  borderColor: palette.accent,
                  child: Column(
                    children: [
                      Icon(Icons.bolt_rounded, size: 54, color: palette.accent),
                      const SizedBox(height: 12),
                      Text(
                        '$_correct / ${_questions.length} ($pct%)',
                        style: SolaraTypography.latin(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Personal SRS states updated from your cram session.',
                        textAlign: TextAlign.center,
                        style: SolaraTypography.latin(
                          fontSize: 13.5,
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

    final current = _questions[_index];
    final w = current.word;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} (${_index + 1}/${_questions.length})'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SolaraCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TYPE THE SPANISH WORD',
                              style: SolaraTypography.latin(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: palette.accent,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              w.english,
                              style: SolaraTypography.latin(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(
                                w.arabic,
                                style: SolaraTypography.arabic(
                                  fontSize: 18,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _ctrl,
                        focusNode: _focus,
                        enabled: !_answered,
                        autofocus: true,
                        onSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(
                          hintText: 'Write Spanish translation...',
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (!_answered) ...[
                        SpanishAccentBar(controller: _ctrl, focusNode: _focus),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: _submit,
                          child: const Text('Check'),
                        ),
                      ] else ...[
                        SolaraCard(
                          padding: const EdgeInsets.all(14),
                          borderColor: _lastCorrect
                              ? palette.mastery
                              : AppColors.feminineRose,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _lastCorrect
                                      ? 'Correct: ${w.displayWithArticle}'
                                      : 'Answer: ${w.displayWithArticle}',
                                  style: SolaraTypography.latin(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                              TtsPlaybackBar(
                                textToSpeak: w.displayWithArticle,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_answered)
                ElevatedButton(
                  onPressed: _next,
                  child: Text(
                    _index + 1 < _questions.length ? 'Next' : 'Finish',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
