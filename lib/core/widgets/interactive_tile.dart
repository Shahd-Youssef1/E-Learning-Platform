import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

enum TileStyle { lift, bounce, tilt, slide }

/// Exposes hover/press active state and accent color to descendants like [AccentIcon].
class InteractiveTileScope extends InheritedWidget {
  final bool active;
  final bool hovered;
  final bool pressed;
  final Color accent;

  const InteractiveTileScope({
    super.key,
    required this.active,
    required this.hovered,
    required this.pressed,
    required this.accent,
    required super.child,
  });

  static InteractiveTileScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<InteractiveTileScope>();
  }

  static bool isActive(BuildContext context) {
    return maybeOf(context)?.active ?? false;
  }

  @override
  bool updateShouldNotify(InteractiveTileScope oldWidget) {
    return oldWidget.active != active ||
        oldWidget.hovered != hovered ||
        oldWidget.pressed != pressed ||
        oldWidget.accent != accent;
  }
}

/// Interactive container supporting desktop hover motion, accent border & glow,
/// elastic tap press tint, haptic feedback, and a >=140ms press hold window.
class InteractiveTile extends StatefulWidget {
  final Widget child;
  final Color accent;
  final TileStyle style;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final bool showSurface;
  final Color? baseColor;
  final Color? baseBorderColor;
  final double borderWidth;

  const InteractiveTile({
    super.key,
    required this.child,
    required this.accent,
    this.style = TileStyle.lift,
    this.onTap,
    this.radius = 20,
    this.padding,
    this.showSurface = true,
    this.baseColor,
    this.baseBorderColor,
    this.borderWidth = 1,
  });

  @override
  State<InteractiveTile> createState() => _InteractiveTileState();
}

class _InteractiveTileState extends State<InteractiveTile> {
  bool _isHovered = false;
  bool _isPressed = false;
  bool _pendingTap = false;
  DateTime? _pressStartedAt;

  void _setHovered(bool value) {
    if (_isHovered == value) return;
    setState(() => _isHovered = value);
  }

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
      final remaining = 140 - elapsed;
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

  Matrix4 _buildTransform(BuildContext context) {
    final matrix = Matrix4.identity();
    if (!_isHovered || _isPressed) return matrix;

    switch (widget.style) {
      case TileStyle.lift:
        matrix.translateByDouble(0.0, -5.0, 0.0, 1.0);
        break;
      case TileStyle.bounce:
        matrix.translateByDouble(0.0, -3.0, 0.0, 1.0);
        break;
      case TileStyle.tilt:
        matrix.setEntry(3, 2, 0.001);
        matrix.rotateZ(-0.025);
        break;
      case TileStyle.slide:
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        matrix.translateByDouble(isRtl ? -8.0 : 8.0, 0.0, 0.0, 1.0);
        break;
    }
    return matrix;
  }

  @override
  Widget build(BuildContext context) {
    final active = _isHovered || _isPressed;
    final scale = _isPressed ? 0.95 : (_isHovered ? 1.02 : 1.0);
    final baseBg = widget.baseColor ?? AppColors.surface.withValues(alpha: 0.8);

    Color backgroundColor;
    if (_isPressed) {
      backgroundColor = widget.showSurface
          ? Color.alphaBlend(widget.accent.withValues(alpha: 0.18), baseBg)
          : widget.accent.withValues(alpha: 0.18);
    } else if (widget.showSurface) {
      backgroundColor = baseBg;
    } else {
      backgroundColor = Colors.transparent;
    }

    final borderColor = _isPressed
        ? widget.accent
        : (_isHovered
            ? widget.accent.withValues(alpha: 0.75)
            : (widget.showSurface
                ? (widget.baseBorderColor ?? AppColors.border)
                : Colors.transparent));

    final shadows = _isPressed
        ? [
            BoxShadow(
              color: widget.accent.withValues(alpha: 0.45),
              blurRadius: 24,
              spreadRadius: 1,
            ),
          ]
        : _isHovered
            ? [
                BoxShadow(
                  color: widget.accent.withValues(alpha: 0.28),
                  blurRadius: 18,
                ),
              ]
            : const <BoxShadow>[];

    Widget scopedChild = InteractiveTileScope(
      active: active,
      hovered: _isHovered,
      pressed: _isPressed,
      accent: widget.accent,
      child: widget.style == TileStyle.bounce
          ? AnimatedRotation(
              turns: _isHovered && !_isPressed ? -0.006 : 0.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: AnimatedScale(
                scale: _isHovered && !_isPressed ? 1.04 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: widget.child,
              ),
            )
          : widget.child,
    );

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapCancel: _handleTapCancel,
        onTap: widget.onTap == null ? null : _handleTap,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            transformAlignment: Alignment.center,
            transform: _buildTransform(context),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: widget.padding,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(widget.radius),
                border: Border.all(
                  color: borderColor,
                  width: widget.borderWidth,
                ),
                boxShadow: shadows,
              ),
              child: scopedChild,
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon that animates cleanly to [accent] when its enclosing [InteractiveTile]
/// is hovered or pressed (or when [active] is explicitly true).
class AccentIcon extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final Color? baseColor;
  final double size;
  final bool? active;

  const AccentIcon({
    super.key,
    required this.icon,
    required this.accent,
    this.baseColor,
    this.size = 22,
    this.active,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = active ?? InteractiveTileScope.isActive(context);
    final restingColor = baseColor ?? Colors.white70;

    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(
        begin: restingColor,
        end: isActive ? accent : restingColor,
      ),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (context, color, _) {
        return Icon(
          icon,
          size: size,
          color: color ?? restingColor,
        );
      },
    );
  }
}
