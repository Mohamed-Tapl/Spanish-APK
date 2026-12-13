import 'package:flutter/material.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';

/// App-Wide Gender Color Coding Badge:
/// - Masculine (`el` / `un`): Cool Sage Teal (`#2DD4BF`)
/// - Feminine (`la` / `una`): Warm Rose (`#FB7185`)
/// Handles nuanced stressed-`a` feminine nouns (e.g. `el agua` -> `el · F` in Warm Rose).
class GenderBadge extends StatelessWidget {
  const GenderBadge({
    super.key,
    required this.gender,
    this.article,
    this.compact = false,
  });

  final String? gender; // 'm' or 'f'
  final String? article;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (gender != 'm' && gender != 'f') {
      return const SizedBox.shrink();
    }
    final isMasc = gender == 'm';
    final color =
        isMasc ? AppColors.masculineTeal : AppColors.feminineRose;
    final genderTag = isMasc ? 'M' : 'F';
    final label = (article != null && article!.isNotEmpty)
        ? '$article · $genderTag'
        : genderTag;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: SolaraTypography.latin(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
