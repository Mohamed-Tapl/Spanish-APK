import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solara/core/constants/app_colors.dart';
import 'package:solara/core/theme/solara_typography.dart';

/// Tinder-style swipe card for one-handed Commute Mode.
/// Swipe Right = Know it (Emerald), Swipe Left = Review again (Terracotta/Amber).
class SwipeDeckCard extends StatefulWidget {
  const SwipeDeckCard({
    super.key,
    required this.child,
    required this.onSwipeRight,
    required this.onSwipeLeft,
  });

  final Widget child;
  final VoidCallback onSwipeRight;
  final VoidCallback onSwipeLeft;

  @override
  State<SwipeDeckCard> createState() => _SwipeDeckCardState();
}

class _SwipeDeckCardState extends State<SwipeDeckCard>
    with SingleTickerProviderStateMixin {
  Offset _dragOffset = Offset.zero;
  late final AnimationController _resetCtrl;
  Animation<Offset>? _resetAnim;

  @override
  void initState() {
    super.initState();
    _resetCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_resetAnim != null) {
          setState(() => _dragOffset = _resetAnim!.value);
        }
      });
  }

  @override
  void dispose() {
    _resetCtrl.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    _resetCtrl.stop();
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    const threshold = 110.0;
    if (_dragOffset.dx >= threshold ||
        details.velocity.pixelsPerSecond.dx > 700) {
      HapticFeedback.mediumImpact();
      setState(() => _dragOffset = Offset.zero);
      widget.onSwipeRight();
      return;
    }
    if (_dragOffset.dx <= -threshold ||
        details.velocity.pixelsPerSecond.dx < -700) {
      HapticFeedback.lightImpact();
      setState(() => _dragOffset = Offset.zero);
      widget.onSwipeLeft();
      return;
    }

    _resetAnim = Tween<Offset>(
      begin: _dragOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _resetCtrl, curve: Curves.easeOutBack));
    _resetCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.solaraColors;
    final dx = _dragOffset.dx;
    final progress = (dx.abs() / 130).clamp(0.0, 1.0);
    final isRight = dx > 12;
    final isLeft = dx < -12;

    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Transform.translate(
        offset: _dragOffset,
        child: Transform.rotate(
          angle: (dx / 450).clamp(-0.22, 0.22),
          child: Stack(
            children: [
              widget.child,
              if (isRight)
                Positioned(
                  top: 20,
                  left: 20,
                  child: Opacity(
                    opacity: progress,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: palette.mastery.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: palette.mastery, width: 2),
                      ),
                      child: Text(
                        'KNOW IT',
                        style: SolaraTypography.latin(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: palette.mastery,
                        ),
                      ),
                    ),
                  ),
                ),
              if (isLeft)
                Positioned(
                  top: 20,
                  right: 20,
                  child: Opacity(
                    opacity: progress,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: palette.amber.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: palette.amber, width: 2),
                      ),
                      child: Text(
                        'REVIEW AGAIN',
                        style: SolaraTypography.latin(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: palette.amber,
                        ),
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
