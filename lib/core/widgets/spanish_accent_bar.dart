import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';

/// Custom on-screen Spanish Accent Bar (`á é í ó ú ü ñ ¿ ¡`) that inserts directly
/// at the active cursor selection of [controller] while preserving focus.
class SpanishAccentBar extends StatefulWidget {
  const SpanishAccentBar({
    super.key,
    required this.controller,
    this.focusNode,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;

  static const List<String> lowerChars = [
    'á',
    'é',
    'í',
    'ó',
    'ú',
    'ü',
    'ñ',
    '¿',
    '¡',
  ];

  static const List<String> upperChars = [
    'Á',
    'É',
    'Í',
    'Ó',
    'Ú',
    'Ü',
    'Ñ',
    '¿',
    '¡',
  ];

  /// Pure helper for inserting [char] into a [TextEditingValue] at current selection.
  static TextEditingValue insertCharAtSelection(
    TextEditingValue current,
    String char,
  ) {
    final text = current.text;
    final sel = current.selection;
    final int start = sel.isValid ? sel.start : text.length;
    final int end = sel.isValid ? sel.end : text.length;
    final nextText = text.replaceRange(start, end, char);
    final nextCursor = start + char.length;
    return TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextCursor),
    );
  }

  @override
  State<SpanishAccentBar> createState() => _SpanishAccentBarState();
}

class _SpanishAccentBarState extends State<SpanishAccentBar> {
  bool _uppercase = false;

  void _insert(String char) {
    HapticFeedback.selectionClick();
    widget.controller.value =
        SpanishAccentBar.insertCharAtSelection(widget.controller.value, char);
    widget.focusNode?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final chars =
        _uppercase ? SpanishAccentBar.upperChars : SpanishAccentBar.lowerChars;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _AccentKey(
              label: '⇧',
              active: _uppercase,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _uppercase = !_uppercase);
              },
            ),
            const SizedBox(width: 6),
            for (final ch in chars) ...[
              _AccentKey(
                label: ch,
                active: false,
                onTap: () => _insert(ch),
              ),
              const SizedBox(width: 6),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccentKey extends StatelessWidget {
  const _AccentKey({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    return Material(
      color: active ? palette.accent.withValues(alpha: 0.2) : palette.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: active ? palette.accent : palette.border,
            ),
          ),
          child: Text(
            label,
            style: SolaraTypography.latin(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: active ? palette.accent : palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
