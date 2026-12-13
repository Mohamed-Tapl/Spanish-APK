import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/data/models/personal_word.dart';
import 'package:solara/data/models/phrase_entry.dart';
import 'package:solara/data/models/word_entry.dart';
import 'package:solara/data/repositories/word_repository.dart';

final dictionaryFilterProvider = StateProvider<DictionaryFilter>((ref) {
  return const DictionaryFilter();
});

final dictionaryResultsProvider =
    FutureProvider<({List<WordEntry> words, int total})>((ref) async {
  ref.watch(progressRevisionProvider);
  final filter = ref.watch(dictionaryFilterProvider);
  final repo = ref.watch(wordRepositoryProvider);
  final words = await repo.searchWords(filter, limit: 150);
  final total = await repo.countFiltered(filter);
  return (words: words, total: total);
});

final personalQueryProvider = StateProvider<String>((ref) => '');
final personalStageFilterProvider = StateProvider<SrsStage?>((ref) => null);
final personalStarredOnlyProvider = StateProvider<bool>((ref) => false);

final personalDictionaryProvider =
    FutureProvider<List<PersonalWord>>((ref) async {
  ref.watch(progressRevisionProvider);
  final query = ref.watch(personalQueryProvider);
  final stage = ref.watch(personalStageFilterProvider);
  final starredOnly = ref.watch(personalStarredOnlyProvider);
  return ref.watch(srsRepositoryProvider).getPersonalWords(
        query: query,
        stageFilter: stage,
        starredOnly: starredOnly,
      );
});

final phraseCategoriesProvider =
    FutureProvider<List<PhraseCategoryInfo>>((ref) async {
  ref.watch(progressRevisionProvider);
  return ref.watch(phrasebookRepositoryProvider).getCategoriesSummary();
});
