import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/core/widgets/gender_badge.dart';
import 'package:solara/core/widgets/solara_card.dart';
import 'package:solara/features/library/library_providers.dart';
import 'package:solara/features/library/word_detail_sheet.dart';

/// General Dictionary Sub-Tab (3,000 Spanish Words) with instant ES/EN/AR search
/// and multi-filter chips (CEFR, POS, Gender, False Friends, Locked/Unlocked).
class GeneralDictionaryTab extends ConsumerStatefulWidget {
  const GeneralDictionaryTab({super.key});

  @override
  ConsumerState<GeneralDictionaryTab> createState() =>
      _GeneralDictionaryTabState();
}

class _GeneralDictionaryTabState extends ConsumerState<GeneralDictionaryTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      final current = ref.read(dictionaryFilterProvider);
      ref.read(dictionaryFilterProvider.notifier).state =
          current.copyWith(query: val);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final filter = ref.watch(dictionaryFilterProvider);
    final resultsAsync = ref.watch(dictionaryResultsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search Spanish, English, or Arabic...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: filter.query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        ref.read(dictionaryFilterProvider.notifier).state =
                            filter.copyWith(query: '');
                      },
                    )
                  : null,
            ),
          ),
        ),
        // Multi-filter chip strip
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final lvl in ['A1', 'A2', 'B1', 'B2']) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(lvl),
                    selected: filter.cefr == lvl,
                    onSelected: (sel) {
                      ref.read(dictionaryFilterProvider.notifier).state =
                          sel
                              ? filter.copyWith(cefr: lvl)
                              : filter.copyWith(clearCefr: true);
                    },
                  ),
                ),
              ],
              for (final pos in ['noun', 'verb', 'adjective', 'adverb']) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(pos[0].toUpperCase() + pos.substring(1)),
                    selected: filter.pos == pos,
                    onSelected: (sel) {
                      ref.read(dictionaryFilterProvider.notifier).state =
                          sel
                              ? filter.copyWith(pos: pos)
                              : filter.copyWith(clearPos: true);
                    },
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: const Text('M'),
                  selected: filter.gender == 'm',
                  onSelected: (sel) {
                    ref.read(dictionaryFilterProvider.notifier).state = sel
                        ? filter.copyWith(gender: 'm')
                        : filter.copyWith(clearGender: true);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: const Text('F'),
                  selected: filter.gender == 'f',
                  onSelected: (sel) {
                    ref.read(dictionaryFilterProvider.notifier).state = sel
                        ? filter.copyWith(gender: 'f')
                        : filter.copyWith(clearGender: true);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: const Text('False Friends'),
                  selected: filter.falseFriendsOnly,
                  onSelected: (sel) {
                    ref.read(dictionaryFilterProvider.notifier).state =
                        filter.copyWith(falseFriendsOnly: sel);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: const Text('Unlocked'),
                  selected: filter.unlockStatus == true,
                  onSelected: (sel) {
                    ref.read(dictionaryFilterProvider.notifier).state = sel
                        ? filter.copyWith(unlockStatus: true)
                        : filter.copyWith(clearUnlockStatus: true);
                  },
                ),
              ),
              FilterChip(
                label: const Text('Locked'),
                selected: filter.unlockStatus == false,
                onSelected: (sel) {
                  ref.read(dictionaryFilterProvider.notifier).state = sel
                      ? filter.copyWith(unlockStatus: false)
                      : filter.copyWith(clearUnlockStatus: true);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: resultsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (data) {
              final words = data.words;
              if (words.isEmpty) {
                return Center(
                  child: Text(
                    'No words match these filters.',
                    style: SolaraTypography.latin(
                      fontSize: 14,
                      color: palette.textSecondary,
                    ),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 4),
                    child: Text(
                      'Showing ${words.length} of ${data.total} entries',
                      style: SolaraTypography.latin(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textMuted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: words.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final w = words[idx];
                        return SolaraCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          onTap: () => showWordDetailSheet(context, w),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            w.displayWithArticle,
                                            style: SolaraTypography.latin(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (w.isFalseFriend) ...[
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.warning_amber_rounded,
                                            size: 15,
                                            color: AppColors.falseFriendPurple,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      w.english,
                                      style: SolaraTypography.latin(
                                        fontSize: 13.5,
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GenderBadge(
                                        gender: w.gender,
                                        article: w.article,
                                        compact: true,
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.surfaceElevated,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          w.cefr,
                                          style: SolaraTypography.latin(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Icon(
                                    w.isUnlocked
                                        ? Icons.lock_open_rounded
                                        : Icons.lock_outline_rounded,
                                    size: 14,
                                    color: w.isUnlocked
                                        ? palette.mastery
                                        : palette.textMuted,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
