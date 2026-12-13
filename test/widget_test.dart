import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_theme.dart';
import 'package:solara/core/widgets/gender_badge.dart';
import 'package:solara/core/widgets/spanish_accent_bar.dart';
import 'package:solara/core/widgets/tap_to_peek_arabic.dart';

void main() {
  testWidgets('GenderBadge applies Teal for M and Rose for F (including el agua)',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SolaraTheme.dark(),
        home: const Scaffold(
          body: Row(
            children: [
              GenderBadge(gender: 'm', article: 'el'),
              GenderBadge(gender: 'f', article: 'el'),
            ],
          ),
        ),
      ),
    );

    final mascText = tester.widget<Text>(find.text('el · M'));
    expect(mascText.style?.color, AppColors.masculineTeal);

    final femWaterText = tester.widget<Text>(find.text('el · F'));
    expect(femWaterText.style?.color, AppColors.feminineRose);
  });

  testWidgets('TapToPeekArabic reveals RTL Arabic translation on tap',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: SolaraTheme.dark(),
          home: const Scaffold(
            body: TapToPeekArabic(arabicText: 'مكتبة عامة'),
          ),
        ),
      ),
    );

    expect(find.text('Tap to peek Arabic'), findsOneWidget);
    await tester.tap(find.byType(TapToPeekArabic));
    await tester.pumpAndSettle();
    expect(find.text('مكتبة عامة'), findsOneWidget);
  });

  test('SpanishAccentBar inserts diacritic at exact cursor selection', () {
    const initial = TextEditingValue(
      text: 'manana',
      selection: TextSelection.collapsed(offset: 2),
    );
    final updated = SpanishAccentBar.insertCharAtSelection(initial, 'ñ');
    expect(updated.text, 'mañnana');
    expect(updated.selection.baseOffset, 3);
  });
}
