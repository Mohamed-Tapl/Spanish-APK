/// Single conversational turn inside an interactive mini-dialogue.
class DialogueTurn {
  const DialogueTurn({
    required this.turnIndex,
    required this.npcEs,
    required this.npcEn,
    required this.npcAr,
    required this.mode,
    required this.prompt,
    required this.options,
    required this.correctAnswer,
    required this.wordBank,
    required this.tip,
  });

  final int turnIndex;
  final String npcEs;
  final String npcEn;
  final String npcAr;
  final String mode; // 'choice' or 'construct'
  final String prompt;
  final List<String> options;
  final String correctAnswer;
  final List<String> wordBank;
  final String tip;

  bool get isConstructMode => mode == 'construct';

  factory DialogueTurn.fromJson(Map<String, dynamic> json) {
    return DialogueTurn(
      turnIndex: (json['turn_index'] as int?) ?? 0,
      npcEs: json['npc_es'] as String,
      npcEn: json['npc_en'] as String,
      npcAr: json['npc_ar'] as String,
      mode: json['mode'] as String,
      prompt: json['prompt'] as String,
      options: (json['options'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      correctAnswer: json['correct_answer'] as String,
      wordBank: (json['word_bank'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      tip: (json['tip'] as String?) ?? '',
    );
  }
}

/// Interactive multi-turn roleplay mini-dialogue loaded from `dialogues.json`.
class DialogueEntry {
  const DialogueEntry({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.cefr,
    required this.npcName,
    required this.setting,
    required this.turns,
    this.isCompleted = false,
    this.bestScore = 0,
  });

  final String id;
  final String categoryId;
  final String title;
  final String cefr;
  final String npcName;
  final String setting;
  final List<DialogueTurn> turns;
  final bool isCompleted;
  final int bestScore;

  DialogueEntry copyWith({bool? isCompleted, int? bestScore}) {
    return DialogueEntry(
      id: id,
      categoryId: categoryId,
      title: title,
      cefr: cefr,
      npcName: npcName,
      setting: setting,
      turns: turns,
      isCompleted: isCompleted ?? this.isCompleted,
      bestScore: bestScore ?? this.bestScore,
    );
  }

  factory DialogueEntry.fromJson(Map<String, dynamic> json) {
    final turnsRaw = json['turns'] as List<dynamic>? ?? const [];
    return DialogueEntry(
      id: json['id'] as String,
      categoryId: json['category_id'] as String,
      title: json['title'] as String,
      cefr: json['cefr'] as String,
      npcName: json['npc_name'] as String,
      setting: json['setting'] as String,
      turns: turnsRaw
          .map((t) => DialogueTurn.fromJson(t as Map<String, dynamic>))
          .toList(),
    );
  }
}
