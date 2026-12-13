import 'package:solara/data/models/word_entry.dart';

/// Represents today's Daily Vocabulary Mission batch and strict unlock status.
class DailyMission {
  const DailyMission({
    required this.dateKey,
    required this.words,
    required this.studiedIds,
    required this.passedIds,
    required this.failedIds,
    required this.retryWordIds,
  });

  final String dateKey;
  final List<WordEntry> words;
  final Set<String> studiedIds;
  final Set<String> passedIds;
  final Set<String> failedIds;
  final Set<String> retryWordIds;

  int get totalCount => words.length;
  int get studiedCount => studiedIds.length;
  int get passedCount => passedIds.length;
  int get remainingToPassCount =>
      words.where((w) => !passedIds.contains(w.id)).length;
  bool get allCardsStudied =>
      words.isNotEmpty && studiedIds.length >= words.length;
  bool get isCompleted =>
      words.isNotEmpty && passedIds.length >= words.length;

  List<WordEntry> get unpassedWords =>
      words.where((w) => !passedIds.contains(w.id)).toList();

  double get progressRatio =>
      totalCount == 0 ? 0.0 : (passedCount / totalCount).clamp(0.0, 1.0);
}
