import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/data/models/study_activity_day.dart';

/// 16-week (112-day) GitHub-style contribution heatmap reflecting daily study intensity.
class ActivityHeatmap extends StatefulWidget {
  const ActivityHeatmap({
    super.key,
    required this.days,
  });

  final List<StudyActivityDay> days;

  @override
  State<ActivityHeatmap> createState() => _ActivityHeatmapState();
}

class _ActivityHeatmapState extends State<ActivityHeatmap> {
  StudyActivityDay? _selectedDay;

  Color _colorForLevel(int level, SolaraPalette palette) {
    switch (level) {
      case 0:
        return palette.surfaceElevated;
      case 1:
        return palette.accent.withValues(alpha: 0.28);
      case 2:
        return palette.accent.withValues(alpha: 0.52);
      case 3:
        return palette.accent.withValues(alpha: 0.78);
      default:
        return palette.mastery;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final days = widget.days;
    // Group 112 days into 16 columns x 7 rows
    const int totalWeeks = 16;
    const int daysPerWeek = 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(totalWeeks, (weekIdx) {
              return Padding(
                padding: EdgeInsets.only(right: weekIdx == totalWeeks - 1 ? 0 : 4),
                child: Column(
                  children: List.generate(daysPerWeek, (dayIdx) {
                    final linear = weekIdx * daysPerWeek + dayIdx;
                    final day = linear < days.length ? days[linear] : null;
                    final level = day?.intensityLevel ?? 0;
                    final isSelected = _selectedDay?.dateKey == day?.dateKey &&
                        day != null;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: dayIdx == daysPerWeek - 1 ? 0 : 4,
                      ),
                      child: GestureDetector(
                        onTap: day == null
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedDay = day);
                              },
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: _colorForLevel(level, palette),
                            borderRadius: BorderRadius.circular(3.5),
                            border: Border.all(
                              color: isSelected
                                  ? palette.textPrimary
                                  : palette.border.withValues(alpha: 0.45),
                              width: isSelected ? 1.5 : 0.6,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                _selectedDay == null
                    ? 'Tap any square to inspect daily activity'
                    : '${_selectedDay!.dateKey}: ${_selectedDay!.wordsLearned} learned · ${_selectedDay!.reviewsDone} reviews',
                style: SolaraTypography.latin(
                  fontSize: 11.5,
                  color: palette.textSecondary,
                ),
              ),
            ),
            Text(
              'Less',
              style: SolaraTypography.latin(
                fontSize: 10.5,
                color: palette.textMuted,
              ),
            ),
            const SizedBox(width: 4),
            for (var lvl = 0; lvl <= 4; lvl++) ...[
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(left: 3),
                decoration: BoxDecoration(
                  color: _colorForLevel(lvl, palette),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ],
            const SizedBox(width: 4),
            Text(
              'More',
              style: SolaraTypography.latin(
                fontSize: 10.5,
                color: palette.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
