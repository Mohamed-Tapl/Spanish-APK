class GrammarRule {
  const GrammarRule({
    required this.rule,
    required this.exampleEs,
    required this.exampleEn,
    required this.exampleAr,
  });

  final String rule;
  final String exampleEs;
  final String exampleEn;
  final String exampleAr;

  factory GrammarRule.fromJson(Map<String, dynamic> json) {
    return GrammarRule(
      rule: json['rule'] as String,
      exampleEs: json['example_es'] as String,
      exampleEn: json['example_en'] as String,
      exampleAr: json['example_ar'] as String,
    );
  }
}

class GrammarBite {
  const GrammarBite({
    required this.title,
    required this.summary,
    required this.rules,
    required this.commonPitfall,
  });

  final String title;
  final String summary;
  final List<GrammarRule> rules;
  final String commonPitfall;

  factory GrammarBite.fromJson(Map<String, dynamic> json) {
    final rulesRaw = json['rules'] as List<dynamic>? ?? const [];
    return GrammarBite(
      title: json['title'] as String,
      summary: json['summary'] as String,
      rules: rulesRaw
          .map((e) => GrammarRule.fromJson(e as Map<String, dynamic>))
          .toList(),
      commonPitfall: (json['common_pitfall'] as String?) ?? '',
    );
  }
}

class RoadmapMilestone {
  const RoadmapMilestone({
    required this.id,
    required this.cefr,
    required this.order,
    required this.title,
    required this.subtitle,
    required this.wordIds,
    required this.situationalCategories,
    required this.passingScorePercent,
    required this.questionCount,
    required this.grammarBite,
    this.isUnlocked = false,
    this.grammarCompleted = false,
    this.bossExamPassed = false,
    this.bestExamScore = 0,
    this.unlockedWordsInSet = 0,
  });

  final String id;
  final String cefr;
  final int order;
  final String title;
  final String subtitle;
  final List<String> wordIds;
  final List<String> situationalCategories;
  final int passingScorePercent;
  final int questionCount;
  final GrammarBite grammarBite;
  final bool isUnlocked;
  final bool grammarCompleted;
  final bool bossExamPassed;
  final int bestExamScore;
  final int unlockedWordsInSet;

  double get completionRatio {
    final vocabRatio = wordIds.isEmpty
        ? 0.0
        : (unlockedWordsInSet / wordIds.length).clamp(0.0, 1.0);
    final gScore = grammarCompleted ? 0.2 : 0.0;
    final eScore = bossExamPassed ? 0.4 : 0.0;
    return (vocabRatio * 0.4 + gScore + eScore).clamp(0.0, 1.0);
  }

  RoadmapMilestone copyWith({
    bool? isUnlocked,
    bool? grammarCompleted,
    bool? bossExamPassed,
    int? bestExamScore,
    int? unlockedWordsInSet,
  }) {
    return RoadmapMilestone(
      id: id,
      cefr: cefr,
      order: order,
      title: title,
      subtitle: subtitle,
      wordIds: wordIds,
      situationalCategories: situationalCategories,
      passingScorePercent: passingScorePercent,
      questionCount: questionCount,
      grammarBite: grammarBite,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      grammarCompleted: grammarCompleted ?? this.grammarCompleted,
      bossExamPassed: bossExamPassed ?? this.bossExamPassed,
      bestExamScore: bestExamScore ?? this.bestExamScore,
      unlockedWordsInSet: unlockedWordsInSet ?? this.unlockedWordsInSet,
    );
  }

  factory RoadmapMilestone.fromJson(Map<String, dynamic> json) {
    return RoadmapMilestone(
      id: json['id'] as String,
      cefr: json['cefr'] as String,
      order: (json['order'] as int?) ?? 1,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      wordIds: (json['word_ids'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      situationalCategories:
          (json['situational_categories'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      passingScorePercent: (json['passing_score_percent'] as int?) ?? 80,
      questionCount: (json['question_count'] as int?) ?? 15,
      grammarBite:
          GrammarBite.fromJson(json['grammar_bite'] as Map<String, dynamic>),
    );
  }
}
