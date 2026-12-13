import 'dart:convert';

/// Strips Spanish diacritics for accent-insensitive search & fuzzy quiz matching.
String normalizeSpanishText(String input) {
  const Map<String, String> map = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'Á': 'a',
    'É': 'e',
    'Í': 'i',
    'Ó': 'o',
    'Ú': 'u',
    'Ü': 'u',
  };
  final buffer = StringBuffer();
  for (final rune in input.trim().toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    buffer.write(map[ch] ?? ch);
  }
  return buffer.toString();
}

/// 4-tense verb conjugation table across the 6 standard Spanish grammatical persons.
class VerbConjugations {
  const VerbConjugations({
    required this.present,
    required this.preterite,
    required this.imperfect,
    required this.future,
  });

  final Map<String, String> present;
  final Map<String, String> preterite;
  final Map<String, String> imperfect;
  final Map<String, String> future;

  static const List<String> pronounOrder = [
    'yo',
    'tú',
    'él/ella/ud.',
    'nosotros',
    'vosotros',
    'ellos/ellas/uds.',
  ];

  static const List<String> tenseKeys = [
    'present',
    'preterite',
    'imperfect',
    'future',
  ];

  static String tenseLabel(String key) {
    switch (key) {
      case 'present':
        return 'Present';
      case 'preterite':
        return 'Preterite';
      case 'imperfect':
        return 'Imperfect';
      case 'future':
        return 'Future';
      default:
        return key;
    }
  }

  Map<String, String> byTense(String tense) {
    switch (tense) {
      case 'present':
        return present;
      case 'preterite':
        return preterite;
      case 'imperfect':
        return imperfect;
      case 'future':
        return future;
      default:
        return present;
    }
  }

  bool get isIrregular =>
      present.isNotEmpty && preterite.isNotEmpty && future.isNotEmpty;

  factory VerbConjugations.fromJson(Map<String, dynamic> json) {
    Map<String, String> readMap(String key) {
      final raw = json[key];
      if (raw is Map) {
        return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
      return const {};
    }

    return VerbConjugations(
      present: readMap('present'),
      preterite: readMap('preterite'),
      imperfect: readMap('imperfect'),
      future: readMap('future'),
    );
  }

  Map<String, dynamic> toJson() => {
        'present': present,
        'preterite': preterite,
        'imperfect': imperfect,
        'future': future,
      };
}

/// Core vocabulary word entry stored in SQLite (`words` table).
class WordEntry {
  const WordEntry({
    required this.id,
    required this.seqOrder,
    required this.spanish,
    this.article,
    this.gender,
    required this.pos,
    required this.cefr,
    required this.phonetic,
    required this.english,
    required this.arabic,
    required this.exampleEs,
    required this.exampleEn,
    required this.exampleAr,
    required this.isFalseFriend,
    this.falseFriendNote,
    this.conjugations,
    this.isUnlocked = false,
  });

  final String id;
  final int seqOrder;
  final String spanish;
  final String? article;
  final String? gender;
  final String pos;
  final String cefr;
  final String phonetic;
  final String english;
  final String arabic;
  final String exampleEs;
  final String exampleEn;
  final String exampleAr;
  final bool isFalseFriend;
  final String? falseFriendNote;
  final VerbConjugations? conjugations;
  final bool isUnlocked;

  String get displayWithArticle =>
      (article != null && article!.isNotEmpty) ? '$article $spanish' : spanish;

  bool get isHard => cefr == 'B1' || cefr == 'B2' || isFalseFriend;

  bool get isVerb => pos == 'verb' && conjugations != null;

  factory WordEntry.fromJson(Map<String, dynamic> json, {int seqOrder = 0}) {
    final conjRaw = json['conjugations'];
    VerbConjugations? conj;
    if (conjRaw is Map<String, dynamic>) {
      conj = VerbConjugations.fromJson(conjRaw);
    } else if (conjRaw is String && conjRaw.isNotEmpty) {
      final decoded = jsonDecode(conjRaw);
      if (decoded is Map<String, dynamic>) {
        conj = VerbConjugations.fromJson(decoded);
      }
    }

    return WordEntry(
      id: json['id'] as String,
      seqOrder: (json['seq_order'] as int?) ?? seqOrder,
      spanish: json['spanish'] as String,
      article: json['article'] as String?,
      gender: json['gender'] as String?,
      pos: json['pos'] as String,
      cefr: json['cefr'] as String,
      phonetic: json['phonetic'] as String,
      english: json['english'] as String,
      arabic: json['arabic'] as String,
      exampleEs: json['example_es'] as String,
      exampleEn: json['example_en'] as String,
      exampleAr: json['example_ar'] as String,
      isFalseFriend: (json['is_false_friend'] == true) ||
          (json['is_false_friend'] == 1),
      falseFriendNote: json['false_friend_note'] as String?,
      conjugations: conj,
      isUnlocked: (json['is_unlocked'] == 1) || (json['is_unlocked'] == true),
    );
  }

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'seq_order': seqOrder,
        'spanish': spanish,
        'spanish_norm': normalizeSpanishText(spanish),
        'article': article,
        'gender': gender,
        'pos': pos,
        'cefr': cefr,
        'phonetic': phonetic,
        'english': english,
        'english_norm': english.trim().toLowerCase(),
        'arabic': arabic,
        'example_es': exampleEs,
        'example_en': exampleEn,
        'example_ar': exampleAr,
        'is_false_friend': isFalseFriend ? 1 : 0,
        'false_friend_note': falseFriendNote,
        'conjugations_json':
            conjugations != null ? jsonEncode(conjugations!.toJson()) : null,
      };
}
