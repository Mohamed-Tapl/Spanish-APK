import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/theme/solara_typography.dart';
import 'package:solara/data/models/app_settings.dart';

/// Displays RTL Arabic translation in crisp `Cairo` font while honoring the user's
/// global [ArabicDisplayMode] (`Tap-to-Peek`, `Auto-Show on Hard Phrases`, `Always Show`, `Off`).
class TapToPeekArabic extends ConsumerStatefulWidget {
  const TapToPeekArabic({
    super.key,
    required this.arabicText,
    this.isHard = false,
    this.fontSize = 18,
    this.compact = false,
    this.label = 'Tap to peek Arabic',
  });

  final String arabicText;
  final bool isHard;
  final double fontSize;
  final bool compact;
  final String label;

  @override
  ConsumerState<TapToPeekArabic> createState() => _TapToPeekArabicState();
}

class _TapToPeekArabicState extends ConsumerState<TapToPeekArabic> {
  bool _manualRevealed = false;

  @override
  void didUpdateWidget(covariant TapToPeekArabic oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.arabicText != widget.arabicText) {
      _manualRevealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(
      settingsProvider.select((s) => s.arabicDisplayMode),
    );

    if (mode == ArabicDisplayMode.off || widget.arabicText.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final bool autoShown = mode == ArabicDisplayMode.alwaysShow ||
        (mode == ArabicDisplayMode.autoShowHard && widget.isHard);
    final bool isRevealed = autoShown || _manualRevealed;
    final palette = context.solaraColors;

    return GestureDetector(
      onTap: autoShown
          ? null
          : () {
              HapticFeedback.selectionClick();
              setState(() => _manualRevealed = !_manualRevealed);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 12 : 14,
          vertical: widget.compact ? 8 : 11,
        ),
        decoration: BoxDecoration(
          color: isRevealed
              ? palette.surfaceElevated
              : palette.surfaceElevated.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isRevealed
                ? palette.amber.withValues(alpha: 0.45)
                : palette.border,
          ),
        ),
        child: AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: isRevealed
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.visibility_outlined,
                size: 16,
                color: palette.textSecondary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.label,
                  style: SolaraTypography.latin(
                    fontSize: widget.compact ? 12 : 13,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  'اضغط للترجمة',
                  style: SolaraTypography.arabic(
                    fontSize: widget.compact ? 12 : 13,
                    color: palette.amber,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          secondChild: Row(
            children: [
              if (!autoShown)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.visibility_off_outlined,
                    size: 15,
                    color: palette.textMuted,
                  ),
                ),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    widget.arabicText,
                    textAlign: TextAlign.right,
                    style: SolaraTypography.arabic(
                      fontSize: widget.fontSize,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
