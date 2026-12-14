import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

/// Wraps any tappable card with scale-down press feedback, a soft purple glow,
/// haptic selection feedback, and a minimum 90ms pressed window before firing
/// [onTap] so the animation remains visible on fast taps.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final double pressedScale;
  final Color glowColor;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 20,
    this.pressedScale = 0.96,
    this.glowColor = AppColors.primary,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _isPressed = false;
  bool _pendingTap = false;
  DateTime? _pressStartedAt;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    _pressStartedAt = DateTime.now();
    _setPressed(true);
  }

  void _handleTapCancel() {
    _pressStartedAt = null;
    _setPressed(false);
  }

  Future<void> _handleTap() async {
    final callback = widget.onTap;
    if (callback == null || _pendingTap) return;
    _pendingTap = true;

    try {
      HapticFeedback.selectionClick();
      if (!_isPressed) {
        _setPressed(true);
      }

      final startedAt = _pressStartedAt ?? DateTime.now();
      final elapsed = DateTime.now().difference(startedAt).inMilliseconds;
      final remaining = 90 - elapsed;
      if (remaining > 0) {
        await Future<void>.delayed(Duration(milliseconds: remaining));
      }
      if (!mounted) return;

      _pressStartedAt = null;
      _setPressed(false);
      callback();
    } finally {
      _pendingTap = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final duration = _isPressed
        ? const Duration(milliseconds: 110)
        : const Duration(milliseconds: 260);
    final scaleCurve = _isPressed ? Curves.easeOut : Curves.easeOutBack;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapCancel: _handleTapCancel,
      onTap: widget.onTap == null ? null : _handleTap,
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: duration,
        curve: scaleCurve,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: _isPressed
                ? [
                    BoxShadow(
                      color: widget.glowColor.withValues(alpha: 0.35),
                      blurRadius: 22,
                    ),
                  ]
                : const [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
