import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/core/widgets/tap_to_peek_arabic.dart';
import 'package:solara/core/widgets/tts_playback_bar.dart';
import 'package:solara/data/models/dialogue_entry.dart';
import 'package:solara/data/models/word_entry.dart';

class _ChatBubble {
  const _ChatBubble({
    required this.isUser,
    required this.spanish,
    this.english,
    this.arabic,
    this.isCorrect,
    this.tip,
  });

  final bool isUser;
  final String spanish;
  final String? english;
  final String? arabic;
  final bool? isCorrect;
  final String? tip;
}

/// Interactive chat-style multi-turn roleplay mini-dialogue.
class MiniDialogueScreen extends ConsumerStatefulWidget {
  const MiniDialogueScreen({
    super.key,
    required this.dialogue,
  });

  final DialogueEntry dialogue;

  @override
  ConsumerState<MiniDialogueScreen> createState() => _MiniDialogueScreenState();
}

class _MiniDialogueScreenState extends ConsumerState<MiniDialogueScreen> {
  final List<_ChatBubble> _history = [];
  int _turnIdx = 0;
  bool _turnResolved = false;
  int _correctTurns = 0;
  bool _finished = false;

  // For 'construct' mode
  List<String> _shuffledBank = [];
  final List<int> _selectedIndices = [];

  @override
  void initState() {
    super.initState();
    _loadCurrentTurn();
  }

  void _loadCurrentTurn() {
    if (_turnIdx >= widget.dialogue.turns.length) {
      _finishDialogue();
      return;
    }
    final turn = widget.dialogue.turns[_turnIdx];
    _history.add(
      _ChatBubble(
        isUser: false,
        spanish: turn.npcEs,
        english: turn.npcEn,
        arabic: turn.npcAr,
      ),
    );
    _selectedIndices.clear();
    if (turn.isConstructMode) {
      _shuffledBank = List<String>.from(turn.wordBank)
        ..shuffle(Random(_turnIdx + 99));
    } else {
      _shuffledBank = [];
    }
    _turnResolved = false;
  }

  void _submitUserResponse(String response) {
    if (_turnResolved) return;
    final turn = widget.dialogue.turns[_turnIdx];
    final cleanResp = normalizeSpanishText(
      response.replaceAll(RegExp(r'[¿?¡!,.]'), ''),
    );
    final cleanExpected = normalizeSpanishText(
      turn.correctAnswer.replaceAll(RegExp(r'[¿?¡!,.]'), ''),
    );
    final correct = cleanResp == cleanExpected;

    if (correct) {
      HapticFeedback.mediumImpact();
      _correctTurns++;
    } else {
      HapticFeedback.lightImpact();
    }

    setState(() {
      _history.add(
        _ChatBubble(
          isUser: true,
          spanish: response,
          isCorrect: correct,
          tip: correct
              ? turn.tip
              : 'Natural response: "${turn.correctAnswer}". ${turn.tip}',
        ),
      );
      _turnResolved = true;
    });
  }

  Future<void> _advanceTurn() async {
    if (_turnIdx + 1 >= widget.dialogue.turns.length) {
      await _finishDialogue();
    } else {
      setState(() {
        _turnIdx++;
        _loadCurrentTurn();
      });
    }
  }

  Future<void> _finishDialogue() async {
    final total = widget.dialogue.turns.length;
    final score = total == 0 ? 100 : ((_correctTurns / total) * 100).round();
    await ref.read(phrasebookRepositoryProvider).saveDialogueCompletion(
          dialogueId: widget.dialogue.id,
          scorePercent: score,
        );
    await ref.read(streakProvider.notifier).recordTodayActivity();
    ref.read(progressRevisionProvider.notifier).state++;
    if (mounted) {
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final turn = _turnIdx < widget.dialogue.turns.length
        ? widget.dialogue.turns[_turnIdx]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.dialogue.title,
              style: SolaraTypography.latin(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
            Text(
              widget.dialogue.setting,
              style: SolaraTypography.latin(
                fontSize: 11.5,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                itemCount: _history.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, idx) {
                  final b = _history[idx];
                  if (!b.isUser) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.85,
                        ),
                        child: SolaraCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    widget.dialogue.npcName,
                                    style: SolaraTypography.latin(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: palette.accent,
                                    ),
                                  ),
                                  const Spacer(),
                                  TtsPlaybackBar(
                                    textToSpeak: b.spanish,
                                    compact: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                b.spanish,
                                style: SolaraTypography.latin(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                ),
                              ),
                              if (b.english != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  b.english!,
                                  style: SolaraTypography.latin(
                                    fontSize: 12.5,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                              if (b.arabic != null) ...[
                                const SizedBox(height: 8),
                                TapToPeekArabic(
                                  arabicText: b.arabic!,
                                  compact: true,
                                  fontSize: 14.5,
                                  label: 'Peek Arabic line',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  final ok = b.isCorrect ?? true;
                  return Align(
                    alignment: Alignment.centerRight,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.85,
                      ),
                      child: SolaraCard(
                        padding: const EdgeInsets.all(14),
                        borderColor:
                            ok ? palette.mastery : AppColors.feminineRose,
                        backgroundColor:
                            (ok ? palette.mastery : AppColors.feminineRose)
                                .withValues(alpha: 0.12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  ok
                                      ? Icons.check_circle_rounded
                                      : Icons.info_rounded,
                                  size: 16,
                                  color: ok
                                      ? palette.mastery
                                      : AppColors.feminineRose,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  ok ? 'Natural reply' : 'Better phrasing',
                                  style: SolaraTypography.latin(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: ok
                                        ? palette.mastery
                                        : AppColors.feminineRose,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              b.spanish,
                              style: SolaraTypography.latin(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                            if (b.tip != null && b.tip!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                b.tip!,
                                style: SolaraTypography.latin(
                                  fontSize: 12.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Interactive Composer
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: _finished
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Roleplay Complete! $_correctTurns/${widget.dialogue.turns.length} natural responses',
                          textAlign: TextAlign.center,
                          style: SolaraTypography.latin(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: palette.mastery,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Finish Roleplay'),
                        ),
                      ],
                    )
                  : _turnResolved
                      ? ElevatedButton(
                          onPressed: _advanceTurn,
                          child: Text(
                            _turnIdx + 1 >= widget.dialogue.turns.length
                                ? 'Complete Roleplay'
                                : 'Continue Conversation',
                          ),
                        )
                      : turn == null
                          ? const SizedBox.shrink()
                          : turn.isConstructMode
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      turn.prompt,
                                      style: SolaraTypography.latin(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: palette.accent,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      constraints:
                                          const BoxConstraints(minHeight: 46),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: palette.surfaceElevated,
                                        borderRadius: BorderRadius.circular(12),
                                        border:
                                            Border.all(color: palette.border),
                                      ),
                                      child: _selectedIndices.isEmpty
                                          ? Center(
                                              child: Text(
                                                'Tap words below to build your response',
                                                style: SolaraTypography.latin(
                                                  fontSize: 12.5,
                                                  color: palette.textMuted,
                                                ),
                                              ),
                                            )
                                          : Wrap(
                                              spacing: 6,
                                              runSpacing: 6,
                                              children:
                                                  _selectedIndices.map((idx) {
                                                return ActionChip(
                                                  label: Text(
                                                      _shuffledBank[idx]),
                                                  onPressed: () {
                                                    setState(() =>
                                                        _selectedIndices
                                                            .remove(idx));
                                                  },
                                                );
                                              }).toList(),
                                            ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: List.generate(
                                        _shuffledBank.length,
                                        (idx) {
                                          final used =
                                              _selectedIndices.contains(idx);
                                          return ChoiceChip(
                                            label: Text(_shuffledBank[idx]),
                                            selected: used,
                                            onSelected: used
                                                ? null
                                                : (_) {
                                                    HapticFeedback
                                                        .selectionClick();
                                                    setState(() =>
                                                        _selectedIndices
                                                            .add(idx));
                                                  },
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    ElevatedButton(
                                      onPressed: _selectedIndices.isEmpty
                                          ? null
                                          : () {
                                              final sentence = _selectedIndices
                                                  .map((i) => _shuffledBank[i])
                                                  .join(' ');
                                              _submitUserResponse(sentence);
                                            },
                                      child: const Text('Send Reply'),
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      turn.prompt,
                                      style: SolaraTypography.latin(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: palette.accent,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    for (final opt in turn.options) ...[
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 8),
                                        child: OutlinedButton(
                                          onPressed: () =>
                                              _submitUserResponse(opt),
                                          style: OutlinedButton.styleFrom(
                                            alignment: Alignment.centerLeft,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                          ),
                                          child: Text(opt),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
            ),
          ],
        ),
      ),
    );
  }
}
