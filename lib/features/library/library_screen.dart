import 'package:flutter/material.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/features/library/general_dictionary_tab.dart';
import 'package:solara/features/library/personal_dictionary_tab.dart';
import 'package:solara/features/phrasebook/phrasebook_tab.dart';

/// Library Tab with 3 Segmented Sub-Tabs:
/// 1. General Dictionary (3,000 Words)
/// 2. Personal Dictionary
/// 3. Situational Phrasebook & Mini-Dialogues
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _selectedSubTab = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Library',
                    style: SolaraTypography.latin(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        label: Text('3,000 Words'),
                      ),
                      ButtonSegment(
                        value: 1,
                        label: Text('Personal'),
                      ),
                      ButtonSegment(
                        value: 2,
                        label: Text('Phrasebook'),
                      ),
                    ],
                    selected: {_selectedSubTab},
                    onSelectionChanged: (sel) {
                      setState(() => _selectedSubTab = sel.first);
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _selectedSubTab,
                children: const [
                  GeneralDictionaryTab(),
                  PersonalDictionaryTab(),
                  PhrasebookTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
