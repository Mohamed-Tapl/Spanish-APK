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
import 'package:solara/data/models/phrase_entry.dart';
import 'package:solara/features/phrasebook/mini_dialogue_screen.dart';
import 'package:solara/features/phrasebook/phrasebook_tab.dart';

class CategoryDetailScreen extends ConsumerStatefulWidget {
  const CategoryDetailScreen({
    super.key,
    required this.categoryId,
    required this.categoryTitle,
  });

  final String categoryId;
  final String categoryTitle;

  @override
  ConsumerState<CategoryDetailScreen> createState() =>
      _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen> {
  int _segmentIndex = 0; // 0 = Practical Phrases, 1 = Mini-Dialogues
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    ref.watch(progressRevisionProvider);
    final repo = ref.watch(phrasebookRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              PhrasebookTab.iconForCategory(widget.categoryId),
              size: 20,
              color: palette.accent,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.categoryTitle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  icon: Icon(Icons.list_alt_rounded, size: 18),
                  label: Text('Phrases (20)'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: Text('Mini-Dialogues (2)'),
                ),
              ],
              selected: {_segmentIndex},
              onSelectionChanged: (sel) {
                setState(() => _segmentIndex = sel.first);
              },
            ),
          ),
          if (_segmentIndex == 0) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Search phrases in this category...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<PhraseEntry>>(
                future: repo.getPhrasesByCategory(
                  widget.categoryId,
                  query: _searchQuery,
                ),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final phrases = snap.data!;
                  if (phrases.isEmpty) {
                    return const Center(child: Text('No matching phrases.'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: phrases.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final p = phrases[idx];
                      return _PhraseCard(
                        phrase: p,
                        onToggleBookmark: () async {
                          HapticFeedback.selectionClick();
                          await repo.togglePhraseBookmark(p.id, p.isBookmarked);
                          ref.read(progressRevisionProvider.notifier).state++;
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ] else ...[
            Expanded(
              child: FutureBuilder<List<DialogueEntry>>(
                future: repo.getDialoguesByCategory(widget.categoryId),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final dialogues = snap.data!;
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    itemCount: dialogues.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final d = dialogues[idx];
                      return SolaraCard(
                        padding: const EdgeInsets.all(18),
                        borderColor: d.isCompleted
                            ? palette.mastery.withValues(alpha: 0.5)
                            : palette.border,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MiniDialogueScreen(dialogue: d),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: palette.accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${d.cefr} · ${d.turns.length} TURNS',
                                    style: SolaraTypography.latin(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: palette.accent,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (d.isCompleted)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_circle_rounded,
                                          color: palette.mastery, size: 17),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Best ${d.bestScore}%',
                                        style: SolaraTypography.latin(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: palette.mastery,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              d.title,
                              style: SolaraTypography.latin(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${d.npcName} · ${d.setting}',
                              style: SolaraTypography.latin(
                                fontSize: 13,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.forum_rounded,
                                    size: 16, color: palette.accent),
                                const SizedBox(width: 6),
                                Text(
                                  d.isCompleted
                                      ? 'Replay Interactive Roleplay'
                                      : 'Start Interactive Roleplay',
                                  style: SolaraTypography.latin(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: palette.accent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhraseCard extends StatelessWidget {
  const _PhraseCard({
    required this.phrase,
    required this.onToggleBookmark,
  });

  final PhraseEntry phrase;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    return SolaraCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  phrase.cefr,
                  style: SolaraTypography.latin(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              TtsPlaybackBar(textToSpeak: phrase.spanish, compact: true),
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(
                  phrase.isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color:
                      phrase.isBookmarked ? palette.amber : palette.textMuted,
                ),
                onPressed: onToggleBookmark,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            phrase.spanish,
            style: SolaraTypography.latin(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            phrase.phonetic,
            style: SolaraTypography.latin(
              fontSize: 12.5,
              color: palette.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            phrase.english,
            style: SolaraTypography.latin(
              fontSize: 14,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          TapToPeekArabic(
            arabicText: phrase.arabic,
            isHard: phrase.isHard,
            fontSize: 16,
            compact: true,
          ),
          if (phrase.culturalNoteAr.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.amber.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: palette.amber.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'ملاحظة ثقافية ولغوية',
                        style: SolaraTypography.arabic(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: palette.amber,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.lightbulb_outline_rounded,
                          size: 15, color: palette.amber),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      phrase.culturalNoteAr,
                      textAlign: TextAlign.right,
                      style: SolaraTypography.arabic(
                        fontSize: 13.5,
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
    );
  }
}
