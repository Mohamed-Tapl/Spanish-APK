import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/gender_badge.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/core/widgets/spanish_accent_bar.dart';
import 'package:solara/core/widgets/tts_playback_bar.dart';
import 'package:solara/data/models/word_entry.dart';

enum _QuizMode { meaningRecall, contextCloze, exactTyping }

class _QuizItem {
  _QuizItem({
    required this.word,
    required this.mode,
    required this.prompt,
    required this.correctAnswer,
    required this.options,
  });

  final WordEntry word;
  final _QuizMode mode;
  final String prompt;
  final String correctAnswer;
  final List<String> options;
}

/// Mandatory Mastery Quiz enforcing the Strict Unlock Rule:
/// Only passed words unlock into Personal Dictionary; failed words remain in retry_queue.
class MasteryQuizScreen extends ConsumerStatefulWidget {
  const MasteryQuizScreen({
    super.key,
    required this.dateKey,
    required this.targetWords,
  });

  final String dateKey;
  final List<WordEntry> targetWords;

  @override
  ConsumerState<MasteryQuizScreen> createState() => _MasteryQuizScreenState();
}

class _MasteryQuizScreenState extends ConsumerState<MasteryQuizScreen> {
  final List<_QuizItem> _items = [];
  bool _loading = true;
  int _index = 0;
  bool _answered = false;
  bool _lastCorrect = false;
  String? _selectedOption;
  final TextEditingController _typingCtrl = TextEditingController();
  final FocusNode _typingFocus = FocusNode();

  final List<String> _passedIds = [];
  final List<String> _failedIds = [];
  bool _finished = false;
  int _newlyUnlockedCount = 0;

  @override
  void initState() {
    super.initState();
    _buildQuestions();
  }

  @override
  void dispose() {
    _typingCtrl.dispose();
    _typingFocus.dispose();
    super.dispose();
  }

  Future<void> _buildQuestions() async {
    final repo = ref.read(wordRepositoryProvider);
    final rng = Random(42 + widget.targetWords.length);
    final generated = <_QuizItem>[];

    for (var i = 0; i < widget.targetWords.length; i++) {
      final w = widget.targetWords[i];
      final distractors = await repo.getDistractorsFor(w, count: 3);
      final mod = i % 3;

      if (mod == 2) {
        // Exact typing with SpanishAccentBar
        generated.add(
          _QuizItem(
            word: w,
            mode: _QuizMode.exactTyping,
            prompt: 'Type the exact Spanish word for:\n"${w.english}"',
            correctAnswer: w.spanish,
            options: const [],
          ),
        );
      } else if (mod == 1 &&
          w.exampleEs.toLowerCase().contains(w.spanish.toLowerCase())) {
        // Contextual cloze
        final blanked = w.exampleEs.replaceFirst(
          RegExp(RegExp.escape(w.spanish), caseSensitive: false),
          '_____',
        );
        final opts = [
          w.spanish,
          ...distractors.map((d) => d.spanish),
        ]..shuffle(rng);
        generated.add(
          _QuizItem(
            word: w,
            mode: _QuizMode.contextCloze,
            prompt: blanked,
            correctAnswer: w.spanish,
            options: opts,
          ),
        );
      } else {
        // Meaning recall
        final opts = [
          w.english,
          ...distractors.map((d) => d.english),
        ]..shuffle(rng);
        generated.add(
          _QuizItem(
            word: w,
            mode: _QuizMode.meaningRecall,
            prompt: w.displayWithArticle,
            correctAnswer: w.english,
            options: opts,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _items
          ..clear()
          ..addAll(generated);
        _loading = false;
      });
    }
  }

  void _submitChoice(String choice) {
    if (_answered) return;
    final item = _items[_index];
    final correct = choice == item.correctAnswer;
    _recordAnswer(item.word.id, correct, selected: choice);
  }

  void _submitTyped() {
    if (_answered) return;
    final item = _items[_index];
    final typed = _typingCtrl.text.trim().toLowerCase();
    final expected = item.correctAnswer.trim().toLowerCase();
    final expectedWithArticle = item.word.displayWithArticle.toLowerCase();
    final correct = typed == expected ||
        typed == expectedWithArticle ||
        normalizeSpanishText(typed) == normalizeSpanishText(expected);
    _recordAnswer(item.word.id, correct);
  }

  void _recordAnswer(String wordId, bool correct, {String? selected}) {
    if (correct) {
      HapticFeedback.mediumImpact();
      _passedIds.add(wordId);
    } else {
      HapticFeedback.lightImpact();
      _failedIds.add(wordId);
    }
    setState(() {
      _answered = true;
      _lastCorrect = correct;
      _selectedOption = selected;
    });
  }

  Future<void> _nextOrFinish() async {
    if (_index + 1 < _items.length) {
      _typingCtrl.clear();
      setState(() {
        _index++;
        _answered = false;
        _lastCorrect = false;
        _selectedOption = null;
      });
      return;
    }

    final result =
        await ref.read(dailyMissionRepositoryProvider).submitMasteryQuizResults(
              dateKey: widget.dateKey,
              passedWordIds: _passedIds,
              failedWordIds: _failedIds,
            );
    if (_passedIds.isNotEmpty) {
      await ref.read(streakProvider.notifier).recordTodayActivity();
    }
    ref.read(progressRevisionProvider.notifier).state++;

    if (mounted) {
      setState(() {
        _newlyUnlockedCount = result.unlockedCount;
        _finished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_finished) {
      final failedWords = widget.targetWords
          .where((w) => _failedIds.contains(w.id))
          .toList();
      return Scaffold(
        appBar: AppBar(title: const Text('Mastery Quiz Results')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SolaraCard(
                  padding: const EdgeInsets.all(22),
                  borderColor: failedWords.isEmpty
                      ? palette.mastery
                      : palette.amber,
                  child: Column(
                    children: [
                      Icon(
                        failedWords.isEmpty
                            ? Icons.verified_rounded
                            : Icons.replay_circle_filled_rounded,
                        size: 56,
                        color: failedWords.isEmpty
                            ? palette.mastery
                            : palette.amber,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        failedWords.isEmpty
                            ? 'Mission Mastered!'
                            : 'Unlocked $_newlyUnlockedCount · ${failedWords.length} in Retry Queue',
                        textAlign: TextAlign.center,
                        style: SolaraTypography.latin(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        failedWords.isEmpty
                            ? 'Every passed word has been unlocked into your Personal Dictionary and scheduled for SM-2 review.'
                            : 'Only passed words unlock into your Personal Dictionary. Retry the missed words below to unlock them.',
                        textAlign: TextAlign.center,
                        style: SolaraTypography.latin(
                          fontSize: 13.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (failedWords.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    'Words Held in Retry Queue',
                    style: SolaraTypography.latin(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      itemCount: failedWords.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final w = failedWords[i];
                        return SolaraCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                        fontSize: 13,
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
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => MasteryQuizScreen(
                            dateKey: widget.dateKey,
                            targetWords: failedWords,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.replay_rounded),
                    label: Text('Retry ${failedWords.length} Missed Words'),
                  ),
                ] else
                  const Spacer(),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Today'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final item = _items[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('Mastery Quiz (${_index + 1}/${_items.length})'),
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
                  value: (_index + 1) / _items.length,
                  minHeight: 6,
                  backgroundColor: palette.surfaceElevated,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 18),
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
                            Row(
                              children: [
                                Text(
                                  item.mode == _QuizMode.exactTyping
                                      ? 'EXACT TYPING'
                                      : item.mode == _QuizMode.contextCloze
                                          ? 'COMPLETE THE SENTENCE'
                                          : 'CHOOSE THE MEANING',
                                  style: SolaraTypography.latin(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: palette.accent,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const Spacer(),
                                GenderBadge(
                                  gender: item.word.gender,
                                  article: item.word.article,
                                  compact: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              item.prompt,
                              style: SolaraTypography.latin(
                                fontSize: item.mode == _QuizMode.meaningRecall
                                    ? 26
                                    : 18,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                            if (item.mode == _QuizMode.meaningRecall) ...[
                              const SizedBox(height: 12),
                              TtsPlaybackBar(
                                textToSpeak: item.word.displayWithArticle,
                                compact: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (item.mode == _QuizMode.exactTyping) ...[
                        TextField(
                          controller: _typingCtrl,
                          focusNode: _typingFocus,
                          enabled: !_answered,
                          autofocus: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submitTyped(),
                          decoration: const InputDecoration(
                            hintText: 'Type Spanish word...',
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (!_answered) ...[
                          SpanishAccentBar(
                            controller: _typingCtrl,
                            focusNode: _typingFocus,
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: _submitTyped,
                            child: const Text('Check Answer'),
                          ),
                        ],
                      ] else ...[
                        for (final opt in item.options) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _QuizOptionTile(
                              label: opt,
                              answered: _answered,
                              isCorrect: opt == item.correctAnswer,
                              isSelected: opt == _selectedOption,
                              onTap: () => _submitChoice(opt),
                            ),
                          ),
                        ],
                      ],
                      if (_answered) ...[
                        const SizedBox(height: 12),
                        SolaraCard(
                          padding: const EdgeInsets.all(14),
                          borderColor: _lastCorrect
                              ? palette.mastery
                              : AppColors.feminineRose,
                          backgroundColor: (_lastCorrect
                                  ? palette.mastery
                                  : AppColors.feminineRose)
                              .withValues(alpha: 0.1),
                          child: Row(
                            children: [
                              Icon(
                                _lastCorrect
                                    ? Icons.check_circle_rounded
                                    : Icons.error_rounded,
                                color: _lastCorrect
                                    ? palette.mastery
                                    : AppColors.feminineRose,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _lastCorrect
                                      ? 'Unlocked! "${item.word.displayWithArticle}" → ${item.word.english}'
                                      : 'Correct: "${item.word.displayWithArticle}" (${item.word.english}). Held for retry.',
                                  style: SolaraTypography.latin(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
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
                  onPressed: _nextOrFinish,
                  child: Text(
                    _index + 1 < _items.length
                        ? 'Continue'
                        : 'Finish & Unlock Words',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizOptionTile extends StatelessWidget {
  const _QuizOptionTile({
    required this.label,
    required this.answered,
    required this.isCorrect,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool answered;
  final bool isCorrect;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    Color border = palette.border;
    Color bg = palette.surface;
    if (answered) {
      if (isCorrect) {
        border = palette.mastery;
        bg = palette.mastery.withValues(alpha: 0.14);
      } else if (isSelected) {
        border = AppColors.feminineRose;
        bg = AppColors.feminineRose.withValues(alpha: 0.14);
      }
    }

    return SolaraCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      borderColor: border,
      backgroundColor: bg,
      onTap: answered ? null : onTap,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: SolaraTypography.latin(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
          ),
          if (answered && isCorrect)
            Icon(Icons.check_circle_rounded, color: palette.mastery, size: 20)
          else if (answered && isSelected && !isCorrect)
            const Icon(Icons.cancel_rounded,
                color: AppColors.feminineRose, size: 20),
        ],
      ),
    );
  }
}
