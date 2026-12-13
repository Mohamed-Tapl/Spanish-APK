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
import 'package:solara/data/models/word_entry.dart';

class _VerbPrompt {
  const _VerbPrompt({
    required this.verb,
    required this.tense,
    required this.pronoun,
    required this.expectedForm,
  });

  final WordEntry verb;
  final String tense;
  final String pronoun;
  final String expectedForm;
}

/// Standalone Rapid-Fire Verb Conjugation Drill across Present, Preterite,
/// Imperfect, and Future tenses. Can drill a single [focusedVerb] or a filtered CEFR pool.
class VerbDrillScreen extends ConsumerStatefulWidget {
  const VerbDrillScreen({
    super.key,
    this.focusedVerb,
  });

  final WordEntry? focusedVerb;

  @override
  ConsumerState<VerbDrillScreen> createState() => _VerbDrillScreenState();
}

class _VerbDrillScreenState extends ConsumerState<VerbDrillScreen> {
  String _cefrFilter = 'ALL';
  final Set<String> _selectedTenses = {'present', 'preterite'};
  List<WordEntry> _pool = [];
  bool _loading = true;

  _VerbPrompt? _current;
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _checked = false;
  bool _isCorrect = false;
  int _combo = 0;
  int _bestCombo = 0;
  int _practiced = 0;
  int _correctTotal = 0;
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _loadPool();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _loadPool() async {
    setState(() => _loading = true);
    if (widget.focusedVerb != null && widget.focusedVerb!.conjugations != null) {
      _pool = [widget.focusedVerb!];
    } else {
      _pool = await ref.read(wordRepositoryProvider).getVerbs(
            cefr: _cefrFilter,
            limit: 250,
          );
    }
    if (!mounted) return;
    setState(() => _loading = false);
    _nextPrompt();
  }

  void _nextPrompt() {
    if (_pool.isEmpty) {
      setState(() => _current = null);
      return;
    }
    final tenses = _selectedTenses.isEmpty
        ? ['present']
        : _selectedTenses.toList();
    final verb = _pool[_rng.nextInt(_pool.length)];
    final tense = tenses[_rng.nextInt(tenses.length)];
    final conj = verb.conjugations!;
    final tMap = conj.byTense(tense);
    final pronouns = VerbConjugations.pronounOrder
        .where((p) => (tMap[p] ?? '').isNotEmpty)
        .toList();
    if (pronouns.isEmpty) return;
    final pronoun = pronouns[_rng.nextInt(pronouns.length)];
    final expected = tMap[pronoun]!;

    _ctrl.clear();
    setState(() {
      _current = _VerbPrompt(
        verb: verb,
        tense: tense,
        pronoun: pronoun,
        expectedForm: expected,
      );
      _checked = false;
      _isCorrect = false;
    });
  }

  void _checkAnswer() {
    final cur = _current;
    if (cur == null || _checked) return;
    final typed = _ctrl.text.trim().toLowerCase();
    final expected = cur.expectedForm.trim().toLowerCase();
    final correct = typed == expected;

    if (correct) {
      HapticFeedback.mediumImpact();
      _combo++;
      _correctTotal++;
      if (_combo > _bestCombo) _bestCombo = _combo;
    } else {
      HapticFeedback.lightImpact();
      _combo = 0;
    }
    _practiced++;
    setState(() {
      _checked = true;
      _isCorrect = correct;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final isSingle = widget.focusedVerb != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isSingle
              ? 'Drill: ${widget.focusedVerb!.spanish}'
              : 'Verb Conjugation Drill',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: palette.amber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '🔥 $_combo · $_correctTotal/$_practiced',
                  style: SolaraTypography.latin(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: palette.amber,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Tense Selector Chips
            Text(
              'Active Tenses',
              style: SolaraTypography.latin(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: VerbConjugations.tenseKeys.map((t) {
                final selected = _selectedTenses.contains(t);
                return FilterChip(
                  label: Text(VerbConjugations.tenseLabel(t)),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedTenses.add(t);
                      } else if (_selectedTenses.length > 1) {
                        _selectedTenses.remove(t);
                      }
                    });
                    _nextPrompt();
                  },
                );
              }).toList(),
            ),
            if (!isSingle) ...[
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['ALL', 'A1', 'A2', 'B1', 'B2'].map((lvl) {
                    final active = _cefrFilter == lvl;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(lvl == 'ALL' ? 'All Levels' : lvl),
                        selected: active,
                        onSelected: (_) {
                          setState(() => _cefrFilter = lvl);
                          _loadPool();
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_current == null)
              const SolaraCard(
                child: Text('No verbs available for this filter.'),
              )
            else ...[
              SolaraCard(
                padding: const EdgeInsets.all(20),
                borderColor: palette.accent.withValues(alpha: 0.4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${VerbConjugations.tenseLabel(_current!.tense).toUpperCase()} · ${_current!.verb.cefr}',
                            style: SolaraTypography.latin(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: palette.accent,
                            ),
                          ),
                        ),
                        const Spacer(),
                        TtsPlaybackBar(
                          textToSpeak: _current!.verb.spanish,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _current!.verb.spanish,
                      style: SolaraTypography.latin(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      _current!.verb.english,
                      style: SolaraTypography.latin(
                        fontSize: 14,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Pronoun: ',
                            style: SolaraTypography.latin(
                              fontSize: 13.5,
                              color: palette.textSecondary,
                            ),
                          ),
                          Text(
                            _current!.pronoun,
                            style: SolaraTypography.latin(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: palette.masculine,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _ctrl,
                focusNode: _focus,
                enabled: !_checked,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _checkAnswer(),
                decoration: InputDecoration(
                  hintText: 'Conjugate for "${_current!.pronoun}"...',
                ),
              ),
              const SizedBox(height: 10),
              if (!_checked) ...[
                SpanishAccentBar(controller: _ctrl, focusNode: _focus),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _checkAnswer,
                  child: const Text('Check Conjugation'),
                ),
              ] else ...[
                SolaraCard(
                  padding: const EdgeInsets.all(14),
                  borderColor: _isCorrect
                      ? palette.mastery
                      : AppColors.feminineRose,
                  backgroundColor: (_isCorrect
                          ? palette.mastery
                          : AppColors.feminineRose)
                      .withValues(alpha: 0.1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: _isCorrect
                                ? palette.mastery
                                : AppColors.feminineRose,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _isCorrect
                                  ? 'Exact match: ${_current!.expectedForm}'
                                  : 'Expected: ${_current!.expectedForm}',
                              style: SolaraTypography.latin(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          TtsPlaybackBar(
                            textToSpeak: _current!.expectedForm,
                            compact: true,
                          ),
                        ],
                      ),
                      if (!_isCorrect) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Full ${VerbConjugations.tenseLabel(_current!.tense)} table:',
                          style: SolaraTypography.latin(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _current!.verb.conjugations!
                              .byTense(_current!.tense)
                              .entries
                              .map((e) => Text(
                                    '${e.key}: ${e.value}',
                                    style: SolaraTypography.latin(
                                      fontSize: 12,
                                      color: palette.textPrimary,
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _nextPrompt,
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text('Next Verb'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
