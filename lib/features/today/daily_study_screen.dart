import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/flip_study_card.dart';
import 'package:solara/core/widgets/gender_badge.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/core/widgets/tap_to_peek_arabic.dart';
import 'package:solara/core/widgets/tts_playback_bar.dart';
import 'package:solara/data/models/daily_mission.dart';
import 'package:solara/data/models/word_entry.dart';
import 'package:solara/features/today/mastery_quiz_screen.dart';

/// Interactive 3D flip card study deck for the Daily Vocabulary Mission.
class DailyStudyScreen extends ConsumerStatefulWidget {
  const DailyStudyScreen({
    super.key,
    required this.mission,
  });

  final DailyMission mission;

  @override
  ConsumerState<DailyStudyScreen> createState() => _DailyStudyScreenState();
}

class _DailyStudyScreenState extends ConsumerState<DailyStudyScreen> {
  late final PageController _pageController;
  int _currentIndex = 0;
  final Map<int, bool> _flippedMap = {};
  final Set<String> _studiedLocal = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _studiedLocal.addAll(widget.mission.studiedIds);
    if (widget.mission.words.isNotEmpty) {
      _markCurrentStudied(0);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _markCurrentStudied(int idx) {
    final word = widget.mission.words[idx];
    if (_studiedLocal.add(word.id)) {
      ref.read(dailyMissionRepositoryProvider).markWordStudied(
            dateKey: widget.mission.dateKey,
            wordId: word.id,
          );
      ref.read(progressRevisionProvider.notifier).state++;
    }
  }

  Future<void> _goToMasteryQuiz() async {
    await ref
        .read(dailyMissionRepositoryProvider)
        .markAllStudied(dateKey: widget.mission.dateKey);
    ref.read(progressRevisionProvider.notifier).state++;
    if (!mounted) return;
    final targets = widget.mission.unpassedWords.isNotEmpty
        ? widget.mission.unpassedWords
        : widget.mission.words;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MasteryQuizScreen(
          dateKey: widget.mission.dateKey,
          targetWords: targets,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final words = widget.mission.words;
    final isLast = _currentIndex >= words.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('Study Cards (${_currentIndex + 1}/${words.length})'),
        actions: [
          TextButton(
            onPressed: _goToMasteryQuiz,
            child: Text(
              'Start Quiz',
              style: SolaraTypography.latin(
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: words.isEmpty ? 0 : (_currentIndex + 1) / words.length,
                  minHeight: 6,
                  backgroundColor: palette.surfaceElevated,
                  color: palette.accent,
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: words.length,
                onPageChanged: (idx) {
                  setState(() => _currentIndex = idx);
                  _markCurrentStudied(idx);
                },
                itemBuilder: (context, idx) {
                  final word = words[idx];
                  final isFlipped = _flippedMap[idx] ?? false;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: FlipStudyCard(
                      isFlipped: isFlipped,
                      onFlipChanged: (v) =>
                          setState(() => _flippedMap[idx] = v),
                      front: _StudyCardFront(word: word),
                      back: _StudyCardBack(word: word),
                    ),
                  );
                },
              ),
            ),
            // Bottom Controls
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _currentIndex == 0
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                            );
                          },
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Prev'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _flippedMap[_currentIndex] =
                            !(_flippedMap[_currentIndex] ?? false);
                      });
                    },
                    child: Text(
                      (_flippedMap[_currentIndex] ?? false) ? 'Front' : 'Flip',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        if (isLast) {
                          _goToMasteryQuiz();
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
                      icon: Icon(
                        isLast
                            ? Icons.quiz_rounded
                            : Icons.arrow_forward_rounded,
                        size: 19,
                      ),
                      label: Text(isLast ? 'Take Mastery Quiz' : 'Next Card'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudyCardFront extends StatelessWidget {
  const _StudyCardFront({required this.word});

  final WordEntry word;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    return SolaraCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${word.cefr} · ${word.pos}',
                  style: SolaraTypography.latin(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              GenderBadge(gender: word.gender, article: word.article),
            ],
          ),
          Column(
            children: [
              Text(
                word.displayWithArticle,
                textAlign: TextAlign.center,
                style: SolaraTypography.latin(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                word.phonetic,
                style: SolaraTypography.latin(
                  fontSize: 15,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              TtsPlaybackBar(textToSpeak: word.displayWithArticle),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.touch_app_rounded, size: 16, color: palette.textMuted),
              const SizedBox(width: 6),
              Text(
                'Tap card to flip for meaning & examples',
                style: SolaraTypography.latin(
                  fontSize: 12.5,
                  color: palette.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StudyCardBack extends StatelessWidget {
  const _StudyCardBack({required this.word});

  final WordEntry word;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    return SolaraCard(
      padding: const EdgeInsets.all(22),
      borderColor: palette.accent.withValues(alpha: 0.45),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    word.displayWithArticle,
                    style: SolaraTypography.latin(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                GenderBadge(
                  gender: word.gender,
                  article: word.article,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              word.english,
              style: SolaraTypography.latin(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
            const SizedBox(height: 12),
            TapToPeekArabic(
              arabicText: word.arabic,
              isHard: word.isHard,
              fontSize: 19,
            ),
            if (word.isFalseFriend && word.falseFriendNote != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.falseFriendPurple.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.falseFriendPurple.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.falseFriendPurple,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        word.falseFriendNote!,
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
            ],
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'IN CONTEXT',
                        style: SolaraTypography.latin(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: palette.textMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const Spacer(),
                      TtsPlaybackBar(
                        textToSpeak: word.exampleEs,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    word.exampleEs,
                    style: SolaraTypography.latin(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    word.exampleEn,
                    style: SolaraTypography.latin(
                      fontSize: 13.5,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TapToPeekArabic(
                    arabicText: word.exampleAr,
                    isHard: word.isHard,
                    fontSize: 15,
                    compact: true,
                    label: 'Peek Arabic example',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
