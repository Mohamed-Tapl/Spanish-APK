import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/providers/app_providers.dart';
import 'package:solara/core/services/tts_service.dart';
import 'package:solara/core/theme/solara_typography.dart';

/// Dedicated Normal (1.0x) and Slow (0.75x) TTS audio playback controls.
class TtsPlaybackBar extends ConsumerWidget {
  const TtsPlaybackBar({
    super.key,
    required this.textToSpeak,
    this.compact = false,
  });

  final String textToSpeak;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.solaraColors;
    final ttsCtrl = ref.read(ttsControllerProvider.notifier);
    final accent = ref.watch(ttsControllerProvider.select((s) => s.activeAccent));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TtsButton(
          icon: Icons.volume_up_rounded,
          label: compact ? '1.0x' : '1.0x ($accent)',
          color: palette.accent,
          compact: compact,
          onTap: () {
            HapticFeedback.selectionClick();
            ttsCtrl.speakNormal(textToSpeak);
          },
        ),
        const SizedBox(width: 8),
        _TtsButton(
          icon: Icons.slow_motion_video_rounded,
          label: '0.75x',
          color: palette.masculine,
          compact: compact,
          onTap: () {
            HapticFeedback.selectionClick();
            ttsCtrl.speakSlow(textToSpeak);
          },
        ),
      ],
    );
  }
}

class _TtsButton extends StatelessWidget {
  const _TtsButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 12,
            vertical: compact ? 6 : 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: compact ? 16 : 18, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: SolaraTypography.latin(
                  fontSize: compact ? 12 : 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Non-intrusive notice shown when Spanish TTS voice packs are missing on Android,
/// offering a one-tap jump to Android TTS settings.
class MissingVoiceNotice extends ConsumerWidget {
  const MissingVoiceNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ttsState = ref.watch(ttsControllerProvider);
    if (ttsState.status != TtsVoiceStatus.missingSpanishVoice ||
        ttsState.noticeDismissed) {
      return const SizedBox.shrink();
    }
    final palette = context.solaraColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.amber.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(Icons.record_voice_over_outlined,
              color: palette.amber, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offline Spanish TTS voice not installed',
                  style: SolaraTypography.latin(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  'Install Spanish (${ttsState.activeAccent}) in Android TTS settings for audio.',
                  style: SolaraTypography.latin(
                    fontSize: 11.5,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              ref.read(ttsControllerProvider.notifier).openSystemSettings();
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              foregroundColor: palette.amber,
            ),
            child: const Text('Settings'),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 18, color: palette.textMuted),
            onPressed: () {
              ref.read(ttsControllerProvider.notifier).dismissNotice();
            },
            tooltip: 'Dismiss',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
        ],
      ),
    );
  }
}
