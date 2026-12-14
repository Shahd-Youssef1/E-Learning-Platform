import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

/// Reusable tappable icon with consistent press color transition, scale bounce,
/// haptic feedback, and a minimum 44x44 logical tap target.
class AnimatedTapIcon extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final Color pressedColor;
  final String? tooltip;
  final bool useSurface;
  final double borderRadius;
  final double? containerSize;
  final BoxDecoration? decoration;
  final Widget? overlay;

  const AnimatedTapIcon({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 22,
    this.color = Colors.white70,
    this.pressedColor = AppColors.primaryLight,
    this.tooltip,
    this.useSurface = false,
    this.borderRadius = 22,
    this.containerSize,
    this.decoration,
    this.overlay,
  });

  @override
  State<AnimatedTapIcon> createState() => _AnimatedTapIconState();
}

class _AnimatedTapIconState extends State<AnimatedTapIcon> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    final effectiveDecoration = widget.decoration ??
        (widget.useSurface
            ? BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: Border.all(
                  color: _isPressed
                      ? widget.pressedColor.withValues(alpha: 0.7)
                      : AppColors.border,
                  width: 1,
                ),
              )
            : null);
    final boxSize = widget.containerSize ?? 44.0;

    Widget content = SizedBox.square(
      dimension: boxSize,
      child: AnimatedScale(
        scale: _isPressed ? 0.85 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          width: boxSize,
          height: boxSize,
          decoration: effectiveDecoration,
          child: Center(
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                begin: widget.color,
                end: _isPressed ? widget.pressedColor : widget.color,
              ),
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              builder: (context, animatedColor, _) {
                final iconWidget = Icon(
                  widget.icon,
                  size: widget.size,
                  color: animatedColor ?? widget.color,
                );
                if (widget.overlay == null) {
                  return iconWidget;
                }
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    iconWidget,
                    widget.overlay!,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );

    content = Semantics(
      button: true,
      enabled: enabled,
      label: widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled
            ? (_) {
                _setPressed(false);
                HapticFeedback.selectionClick();
                widget.onTap?.call();
              }
            : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: content,
      ),
    );

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      return Tooltip(
        message: widget.tooltip!,
        child: content,
      );
    }
    return content;
  }
}
