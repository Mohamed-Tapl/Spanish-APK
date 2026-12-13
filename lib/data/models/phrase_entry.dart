/// Situational phrasebook entry stored in SQLite (`phrases` table).
class PhraseEntry {
  const PhraseEntry({
    required this.id,
    required this.categoryId,
    required this.categoryTitle,
    required this.cefr,
    required this.spanish,
    required this.phonetic,
    required this.english,
    required this.arabic,
    required this.culturalNoteAr,
    required this.isHard,
    this.isBookmarked = false,
  });

  final String id;
  final String categoryId;
  final String categoryTitle;
  final String cefr;
  final String spanish;
  final String phonetic;
  final String english;
  final String arabic;
  final String culturalNoteAr;
  final bool isHard;
  final bool isBookmarked;

  factory PhraseEntry.fromJson(Map<String, dynamic> json) {
    return PhraseEntry(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      categoryTitle: json['category_title'] as String,
      cefr: json['cefr'] as String,
      spanish: json['spanish'] as String,
      phonetic: json['phonetic'] as String,
      english: json['english'] as String,
      arabic: json['arabic'] as String,
      culturalNoteAr: (json['cultural_note_ar'] as String?) ?? '',
      isHard: (json['is_hard'] == true) || (json['is_hard'] == 1),
      isBookmarked:
          (json['is_bookmarked'] == true) || (json['is_bookmarked'] == 1),
    );
  }

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'category_id': categoryId,
        'category_title': categoryTitle,
        'cefr': cefr,
        'spanish': spanish,
        'phonetic': phonetic,
        'english': english,
        'arabic': arabic,
        'cultural_note_ar': culturalNoteAr,
        'is_hard': isHard ? 1 : 0,
      };
}

/// Summary metadata for each of the 10 situational phrasebook categories.
class PhraseCategoryInfo {
  const PhraseCategoryInfo({
    required this.id,
    required this.title,
    required this.phraseCount,
    required this.dialogueCount,
    required this.completedDialogues,
  });

  final String id;
  final String title;
  final int phraseCount;
  final int dialogueCount;
  final int completedDialogues;
}
