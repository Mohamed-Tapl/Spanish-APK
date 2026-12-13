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
import 'package:solara/data/models/roadmap_milestone.dart';
import 'package:solara/data/models/word_entry.dart';

enum _BossQuestionType {
  exactSpelling,
  sentenceReconstruction,
  verbConjugationBlank,
}

class _BossQuestion {
  const _BossQuestion({
    required this.type,
    required this.promptTitle,
    required this.promptBody,
    required this.subHint,
    required this.expectedAnswer,
    this.wordBank = const [],
    this.wordRef,
  });

  final _BossQuestionType type;
  final String promptTitle;
  final String promptBody;
  final String subHint;
  final String expectedAnswer;
  final List<String> wordBank;
  final WordEntry? wordRef;
}

class _ExamAnswerReview {
  const _ExamAnswerReview({
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
  });

  final _BossQuestion question;
  final String userAnswer;
  final bool isCorrect;
}

/// Intensive Boss Exam requiring >= 80% to unlock the next Roadmap milestone.
/// Strictly NO easy multiple-choice: mixes exact typing with SpanishAccentBar,
/// sentence word-order reconstruction, and verb conjugation fill-in-the-blank.
class BossExamScreen extends ConsumerStatefulWidget {
  const BossExamScreen({
    super.key,
    required this.milestone,
  });

  final RoadmapMilestone milestone;

  @override
  ConsumerState<BossExamScreen> createState() => _BossExamScreenState();
}

class _BossExamScreenState extends ConsumerState<BossExamScreen> {
  final List<_BossQuestion> _questions = [];
  bool _loading = true;
  int _index = 0;

  final TextEditingController _typingCtrl = TextEditingController();
  final FocusNode _typingFocus = FocusNode();
  final List<int> _selectedTokenIndices = [];

  final List<_ExamAnswerReview> _reviews = [];
  bool _finished = false;
  bool _passed = false;
  int _finalScorePercent = 0;

  @override
  void initState() {
    super.initState();
    _generateExam();
  }

  @override
  void dispose() {
    _typingCtrl.dispose();
    _typingFocus.dispose();
    super.dispose();
  }

  Future<void> _generateExam() async {
    final wordRepo = ref.read(wordRepositoryProvider);
    final milestoneWords =
        await wordRepo.getWordsByIds(widget.milestone.wordIds);
    final rng = Random(widget.milestone.order * 37);

    final verbs = milestoneWords.where((w) => w.isVerb).toList()..shuffle(rng);
    final nounsAndOther = milestoneWords.where((w) => !w.isVerb).toList()
      ..shuffle(rng);
    final sentencePool = milestoneWords
        .where((w) => w.exampleEs.split(RegExp(r'\s+')).length >= 4)
        .toList()
      ..shuffle(rng);

    final built = <_BossQuestion>[];
    final targetTotal = widget.milestone.questionCount;
    final distractorTokens = ['pero', 'ayer', 'siempre', 'muy', 'nunca', 'sin'];

    for (var i = 0; i < targetTotal; i++) {
      final kind = i % 3;
      if (kind == 0 && nounsAndOther.isNotEmpty) {
        final w = nounsAndOther[(i ~/ 3) % nounsAndOther.length];
        final expectsArticle =
            w.pos == 'noun' && w.article != null && w.article!.isNotEmpty;
        built.add(
          _BossQuestion(
            type: _BossQuestionType.exactSpelling,
            promptTitle: expectsArticle
                ? 'EXACT TYPING (INCLUDE ARTICLE)'
                : 'EXACT SPANISH SPELLING',
            promptBody: w.english,
            subHint: expectsArticle
                ? 'Include "el" or "la" (${w.pos} · ${w.arabic})'
                : '${w.pos} · ${w.arabic}',
            expectedAnswer: expectsArticle ? w.displayWithArticle : w.spanish,
            wordRef: w,
          ),
        );
      } else if (kind == 1 && sentencePool.isNotEmpty) {
        final w = sentencePool[(i ~/ 3) % sentencePool.length];
        final cleanSentence =
            w.exampleEs.replaceAll(RegExp(r'[¿?¡!.,;:]'), '').trim();
        final tokens = cleanSentence.split(RegExp(r'\s+')).toList();
        final bank = List<String>.from(tokens)
          ..add(distractorTokens[i % distractorTokens.length])
          ..shuffle(rng);
        built.add(
          _BossQuestion(
            type: _BossQuestionType.sentenceReconstruction,
            promptTitle: 'SENTENCE WORD-ORDER RECONSTRUCTION',
            promptBody: w.exampleEn,
            subHint: 'Tap tokens in natural Spanish order (1 distractor included)',
            expectedAnswer: tokens.join(' '),
            wordBank: bank,
            wordRef: w,
          ),
        );
      } else if (verbs.isNotEmpty) {
        final v = verbs[(i ~/ 3) % verbs.length];
        const tenses = VerbConjugations.tenseKeys;
        final tense = tenses[i % tenses.length];
        final tMap = v.conjugations!.byTense(tense);
        const pronouns = VerbConjugations.pronounOrder;
        final pron = pronouns[(i + widget.milestone.order) % pronouns.length];
        final form = tMap[pron] ?? v.spanish;
        built.add(
          _BossQuestion(
            type: _BossQuestionType.verbConjugationBlank,
            promptTitle: 'VERB CONJUGATION FILL-IN-THE-BLANK',
            promptBody: '$pron _____ (${v.spanish} · ${VerbConjugations.tenseLabel(tense)})',
            subHint: 'Meaning: "${v.english}"',
            expectedAnswer: form,
            wordRef: v,
          ),
        );
      } else if (milestoneWords.isNotEmpty) {
        final fallback = milestoneWords[i % milestoneWords.length];
        built.add(
          _BossQuestion(
            type: _BossQuestionType.exactSpelling,
            promptTitle: 'EXACT SPANISH SPELLING',
            promptBody: fallback.english,
            subHint: fallback.arabic,
            expectedAnswer: fallback.displayWithArticle,
            wordRef: fallback,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _questions
          ..clear()
          ..addAll(built);
        _loading = false;
      });
    }
  }

  String _cleanCompare(String s) {
    return s
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[¿?¡!.,;:]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  Future<void> _submitCurrent() async {
    final q = _questions[_index];
    String userAns;
    if (q.type == _BossQuestionType.sentenceReconstruction) {
      userAns = _selectedTokenIndices.map((i) => q.wordBank[i]).join(' ');
    } else {
      userAns = _typingCtrl.text.trim();
    }
    if (userAns.isEmpty) return;

    final isCorrect = _cleanCompare(userAns) == _cleanCompare(q.expectedAnswer);
    if (isCorrect) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    _reviews.add(
      _ExamAnswerReview(
        question: q,
        userAnswer: userAns,
        isCorrect: isCorrect,
      ),
    );

    if (_index + 1 < _questions.length) {
      _typingCtrl.clear();
      _selectedTokenIndices.clear();
      setState(() => _index++);
    } else {
      final correctCount = _reviews.where((r) => r.isCorrect).length;
      final scorePct = ((correctCount / _questions.length) * 100).round();
      final passed =
          await ref.read(roadmapRepositoryProvider).submitBossExamResult(
                milestone: widget.milestone,
                scorePercent: scorePct,
              );
      await ref.read(streakProvider.notifier).recordTodayActivity();
      ref.read(progressRevisionProvider.notifier).state++;
      if (mounted) {
        setState(() {
          _finalScorePercent = scorePct;
          _passed = passed;
          _finished = true;
        });
      }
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
      final correctCount = _reviews.where((r) => r.isCorrect).length;
      return Scaffold(
        appBar: AppBar(title: const Text('Boss Exam Report')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              SolaraCard(
                padding: const EdgeInsets.all(22),
                borderColor:
                    _passed ? palette.mastery : AppColors.feminineRose,
                child: Column(
                  children: [
                    Icon(
                      _passed
                          ? Icons.emoji_events_rounded
                          : Icons.shield_outlined,
                      size: 56,
                      color:
                          _passed ? palette.mastery : AppColors.feminineRose,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _passed
                          ? 'Milestone Boss Defeated!'
                          : 'Score $_finalScorePercent% — Needs ${widget.milestone.passingScorePercent}%',
                      textAlign: TextAlign.center,
                      style: SolaraTypography.latin(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _passed
                          ? '$correctCount/${_questions.length} exact matches ($_finalScorePercent%). Next Roadmap milestone unlocked!'
                          : '$correctCount/${_questions.length} exact matches. Review your answers below and retake when ready.',
                      textAlign: TextAlign.center,
                      style: SolaraTypography.latin(
                        fontSize: 13.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!_passed)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  BossExamScreen(milestone: widget.milestone),
                            ),
                          );
                        },
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Retake Boss Exam'),
                      ),
                    ),
                  if (!_passed) const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to Milestone'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Answer Breakdown',
                style: SolaraTypography.latin(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < _reviews.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SolaraCard(
                    padding: const EdgeInsets.all(14),
                    borderColor: _reviews[i].isCorrect
                        ? palette.mastery.withValues(alpha: 0.45)
                        : AppColors.feminineRose.withValues(alpha: 0.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _reviews[i].isCorrect
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              size: 17,
                              color: _reviews[i].isCorrect
                                  ? palette.mastery
                                  : AppColors.feminineRose,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${i + 1}. ${_reviews[i].question.promptBody}',
                                style: SolaraTypography.latin(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your answer: ${_reviews[i].userAnswer}',
                          style: SolaraTypography.latin(
                            fontSize: 12.5,
                            color: _reviews[i].isCorrect
                                ? palette.mastery
                                : AppColors.feminineRose,
                          ),
                        ),
                        if (!_reviews[i].isCorrect)
                          Text(
                            'Expected: ${_reviews[i].question.expectedAnswer}',
                            style: SolaraTypography.latin(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final q = _questions[_index];
    final canSubmit = q.type == _BossQuestionType.sentenceReconstruction
        ? _selectedTokenIndices.isNotEmpty
        : _typingCtrl.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Boss Exam (${_index + 1}/${_questions.length})',
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _questions.length,
                  minHeight: 6,
                  backgroundColor: palette.surfaceElevated,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SolaraCard(
                        padding: const EdgeInsets.all(20),
                        borderColor: palette.accent.withValues(alpha: 0.4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    q.promptTitle,
                                    style: SolaraTypography.latin(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: palette.accent,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                                if (q.wordRef != null &&
                                    q.type == _BossQuestionType.exactSpelling)
                                  GenderBadge(
                                    gender: q.wordRef!.gender,
                                    compact: true,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              q.promptBody,
                              style: SolaraTypography.latin(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              q.subHint,
                              style: SolaraTypography.latin(
                                fontSize: 13,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (q.type ==
                          _BossQuestionType.sentenceReconstruction) ...[
                        Container(
                          constraints: const BoxConstraints(minHeight: 56),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: palette.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: palette.border),
                          ),
                          child: _selectedTokenIndices.isEmpty
                              ? Center(
                                  child: Text(
                                    'Tap Spanish words below in correct order',
                                    style: SolaraTypography.latin(
                                      fontSize: 13,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                )
                              : Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: _selectedTokenIndices.map((idx) {
                                    return ActionChip(
                                      label: Text(q.wordBank[idx]),
                                      onPressed: () {
                                        setState(() => _selectedTokenIndices
                                            .remove(idx));
                                      },
                                    );
                                  }).toList(),
                                ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(q.wordBank.length, (idx) {
                            final used = _selectedTokenIndices.contains(idx);
                            return ChoiceChip(
                              label: Text(q.wordBank[idx]),
                              selected: used,
                              onSelected: used
                                  ? null
                                  : (_) {
                                      HapticFeedback.selectionClick();
                                      setState(
                                          () => _selectedTokenIndices.add(idx));
                                    },
                            );
                          }),
                        ),
                      ] else ...[
                        TextField(
                          controller: _typingCtrl,
                          focusNode: _typingFocus,
                          autofocus: true,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) {
                            if (canSubmit) _submitCurrent();
                          },
                          decoration: InputDecoration(
                            hintText: q.type ==
                                    _BossQuestionType.verbConjugationBlank
                                ? 'Type conjugated verb form...'
                                : 'Type exact Spanish answer...',
                          ),
                        ),
                        const SizedBox(height: 10),
                        SpanishAccentBar(
                          controller: _typingCtrl,
                          focusNode: _typingFocus,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: canSubmit ? _submitCurrent : null,
                child: Text(
                  _index + 1 < _questions.length
                      ? 'Submit & Next'
                      : 'Finish Boss Exam',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
