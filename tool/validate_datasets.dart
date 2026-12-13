import 'dart:convert';
import 'dart:io';

void main() {
  final errors = <String>[];
  final arabicRegex = RegExp(r'[\u0600-\u06FF]');
  final dummyRegex = RegExp(
    r'\b(word_\d+|placeholder|dummy|sample_word|lorem ipsum)\b',
    caseSensitive: false,
  );
  final markerRegex = RegExp(r'\b(TODO|FIXME|TBD)\b');

  const levelTargets = <String, int>{
    'assets/data/words_a1.json': 500,
    'assets/data/words_a2.json': 600,
    'assets/data/words_b1.json': 900,
    'assets/data/words_b2.json': 1000,
  };

  const expectedPronouns = <String>[
    'yo',
    'tú',
    'él/ella/ud.',
    'nosotros',
    'vosotros',
    'ellos/ellas/uds.',
  ];

  const expectedTenses = <String>[
    'present',
    'preterite',
    'imperfect',
    'future',
  ];

  final globalSpanish = <String>{};
  final globalIds = <String>{};
  final levelCounts = <String, int>{};

  for (final entry in levelTargets.entries) {
    final file = File(entry.key);
    if (!file.existsSync()) {
      errors.add('Missing required dataset file: ${entry.key}');
      continue;
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(file.readAsStringSync());
    } catch (e) {
      errors.add('Invalid JSON in ${entry.key}: $e');
      continue;
    }

    if (decoded is! List) {
      errors.add('${entry.key} must contain a JSON array.');
      continue;
    }

    levelCounts[entry.key] = decoded.length;
    if (decoded.length < entry.value) {
      errors.add(
        '${entry.key} has ${decoded.length} entries; expected >= ${entry.value}.',
      );
    }

    for (var i = 0; i < decoded.length; i++) {
      final item = decoded[i];
      if (item is! Map<String, dynamic>) {
        errors.add('${entry.key}[$i] is not a JSON object.');
        continue;
      }

      final id = (item['id'] as String?)?.trim() ?? '';
      final spanish = (item['spanish'] as String?)?.trim() ?? '';
      final english = (item['english'] as String?)?.trim() ?? '';
      final arabic = (item['arabic'] as String?)?.trim() ?? '';
      final pos = (item['pos'] as String?)?.trim() ?? '';
      final exEs = (item['example_es'] as String?)?.trim() ?? '';
      final exEn = (item['example_en'] as String?)?.trim() ?? '';
      final exAr = (item['example_ar'] as String?)?.trim() ?? '';

      if (id.isEmpty || !globalIds.add(id)) {
        errors.add('${entry.key}[$i] has empty or duplicate id "$id".');
      }
      if (spanish.isEmpty || english.isEmpty || arabic.isEmpty) {
        errors.add('${entry.key}[$i] ($id) has empty core translation fields.');
      }
      if (!arabicRegex.hasMatch(arabic) || !arabicRegex.hasMatch(exAr)) {
        errors.add(
          '${entry.key}[$i] ($spanish) is missing valid Arabic script.',
        );
      }
      if (exEs.isEmpty || exEn.isEmpty) {
        errors.add('${entry.key}[$i] ($spanish) has empty example sentence.');
      }
      for (final text in [spanish, english, exEs, exEn]) {
        if (dummyRegex.hasMatch(text) || markerRegex.hasMatch(text)) {
          errors.add(
            '${entry.key}[$i] ($spanish) matched dummy/placeholder pattern: "$text".',
          );
        }
      }

      final lowSpanish = spanish.toLowerCase();
      if (!globalSpanish.add(lowSpanish)) {
        errors.add('Duplicate Spanish lemma across datasets: "$spanish".');
      }

      if (pos == 'verb') {
        final conj = item['conjugations'];
        if (conj is! Map<String, dynamic>) {
          errors.add('Verb "$spanish" ($id) is missing conjugations object.');
        } else {
          for (final tense in expectedTenses) {
            final tMap = conj[tense];
            if (tMap is! Map<String, dynamic>) {
              errors.add('Verb "$spanish" missing tense "$tense".');
              continue;
            }
            for (final pron in expectedPronouns) {
              final form = (tMap[pron] as String?)?.trim() ?? '';
              if (form.isEmpty) {
                errors.add(
                  'Verb "$spanish" missing conjugation for $tense/$pron.',
                );
              }
            }
          }
        }
      }
    }
  }

  if (globalSpanish.length < 3000) {
    errors.add(
      'Total unique Spanish words is ${globalSpanish.length}; expected >= 3000.',
    );
  }

  const requiredCategories = <String>[
    'airport_travel',
    'restaurants_cafes',
    'birthdays_celebrations',
    'living_room_home',
    'bedroom_daily_routine',
    'bathroom_personal_care',
    'shopping_bargaining',
    'socializing_small_talk',
    'emergencies_pharmacy',
    'work_university',
  ];

  // Validate phrases.json
  final phrasesFile = File('assets/data/phrases.json');
  if (!phrasesFile.existsSync()) {
    errors.add('Missing assets/data/phrases.json');
  } else {
    final phrases = jsonDecode(phrasesFile.readAsStringSync()) as List<dynamic>;
    final countsByCat = <String, int>{};
    for (final raw in phrases) {
      final p = raw as Map<String, dynamic>;
      final cat = p['category_id'] as String? ?? '';
      countsByCat[cat] = (countsByCat[cat] ?? 0) + 1;
      if ((p['spanish'] as String? ?? '').trim().isEmpty ||
          (p['english'] as String? ?? '').trim().isEmpty ||
          !arabicRegex.hasMatch(p['arabic'] as String? ?? '')) {
        errors.add('Phrase ${p['id']} has invalid or missing fields.');
      }
    }
    for (final cat in requiredCategories) {
      if ((countsByCat[cat] ?? 0) < 20) {
        errors.add(
          'Phrasebook category "$cat" has ${countsByCat[cat] ?? 0} phrases; expected >= 20.',
        );
      }
    }
  }

  // Validate dialogues.json
  final dialoguesFile = File('assets/data/dialogues.json');
  if (!dialoguesFile.existsSync()) {
    errors.add('Missing assets/data/dialogues.json');
  } else {
    final dialogues =
        jsonDecode(dialoguesFile.readAsStringSync()) as List<dynamic>;
    final dlgByCat = <String, int>{};
    for (final raw in dialogues) {
      final d = raw as Map<String, dynamic>;
      final cat = d['category_id'] as String? ?? '';
      dlgByCat[cat] = (dlgByCat[cat] ?? 0) + 1;
      final turns = d['turns'] as List<dynamic>? ?? const [];
      if (turns.length < 2) {
        errors.add('Dialogue ${d['id']} must have >= 2 turns.');
      }
    }
    for (final cat in requiredCategories) {
      if ((dlgByCat[cat] ?? 0) < 2) {
        errors.add(
          'Dialogue category "$cat" has ${dlgByCat[cat] ?? 0} dialogues; expected >= 2.',
        );
      }
    }
  }

  // Validate roadmap.json
  final roadmapFile = File('assets/data/roadmap.json');
  if (!roadmapFile.existsSync()) {
    errors.add('Missing assets/data/roadmap.json');
  } else {
    final roadmap =
        jsonDecode(roadmapFile.readAsStringSync()) as Map<String, dynamic>;
    final milestones = roadmap['milestones'] as List<dynamic>? ?? const [];
    if (milestones.length < 16) {
      errors.add('Expected 16 milestones in roadmap.json, found ${milestones.length}.');
    }
    for (final raw in milestones) {
      final m = raw as Map<String, dynamic>;
      final wids = m['word_ids'] as List<dynamic>? ?? const [];
      final cats = m['situational_categories'] as List<dynamic>? ?? const [];
      if (wids.isEmpty || cats.length < 2) {
        errors.add('Milestone ${m['id']} has empty word_ids or <2 categories.');
      }
    }
  }

  if (errors.isNotEmpty) {
    stderr.writeln('DATASET VALIDATION FAILED (${errors.length} errors):');
    for (final err in errors.take(30)) {
      stderr.writeln('  - $err');
    }
    exit(1);
  }

  stdout.writeln('DATASET VALIDATION PASSED:');
  for (final e in levelCounts.entries) {
    stdout.writeln('  - ${e.key}: ${e.value} words');
  }
  stdout.writeln('  - Total unique Spanish words: ${globalSpanish.length}');
  stdout.writeln('  - All 10 phrasebook categories >= 20 phrases & >= 2 dialogues');
  stdout.writeln('  - All verbs conjugated & zero placeholders found.');
}
