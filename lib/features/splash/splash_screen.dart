import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/eduflow_logo.dart';
import '../../core/widgets/gradient_background.dart';
import '../../core/widgets/gradient_progress_bar.dart';
import '../auth/screens/login_in.dart';
import '../auth/services/auth_service.dart';
import '../navigation/screens/main_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Duration _totalDuration = Duration(milliseconds: 2800);
  // Clamp single-frame delta so cold-start shader warmup or Android splash
  // dismissal cannot skip past the splash animation.
  static const Duration _maxFrameDelta = Duration(milliseconds: 48);

  late final AnimationController _controller;
  late final Ticker _ticker;
  late final Animation<double> _logoScale;
  late final Animation<double> _glowAnim;
  late final Animation<double> _bookAnim;
  late final Animation<double> _waveAnim;
  late final Animation<double> _dotAnim;
  late final Animation<double> _textAnim;
  late final Animation<double> _taglineAnim;
  late final TextStyle _brandTextStyle;
  late final TextStyle _taglineTextStyle;

  Duration _lastTick = Duration.zero;
  Duration _elapsed = Duration.zero;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _totalDuration,
    );
    _ticker = createTicker(_onTick);

    _brandTextStyle = GoogleFonts.cairo(
      color: Colors.white,
      fontSize: 38,
      fontWeight: FontWeight.w800,
      height: 1.1,
    );
    _taglineTextStyle = GoogleFonts.cairo(
      color: Colors.white70,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.elasticOut),
      ),
    );
    _glowAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );
    _bookAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.5, curve: Curves.easeOutCubic),
    );
    _waveAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 0.75, curve: Curves.easeInOutCubic),
    );
    _dotAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.72, 0.86, curve: Curves.elasticOut),
      ),
    );
    _textAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 0.9, curve: Curves.easeOutCubic),
    );
    _taglineAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.78, 1.0, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_completed && !_ticker.isActive) {
        _ticker.start();
      }
    });
  }

  void _onTick(Duration timestamp) {
    if (!mounted || _completed) return;

    final rawDelta = timestamp - _lastTick;
    _lastTick = timestamp;
    if (rawDelta <= Duration.zero) return;

    final clampedDelta =
        rawDelta > _maxFrameDelta ? _maxFrameDelta : rawDelta;
    _elapsed += clampedDelta;

    final progress =
        (_elapsed.inMicroseconds / _totalDuration.inMicroseconds)
            .clamp(0.0, 1.0);
    _controller.value = progress;

    if (progress >= 1.0) {
      _completed = true;
      _ticker.stop();
      _navigateNext();
    }
  }

  Future<void> _navigateNext() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final pendingInit = AuthService.pendingInitialization;
    if (pendingInit != null) {
      try {
        await pendingInit;
      } catch (_) {}
    }
    if (!mounted) return;

    final Widget targetScreen = AuthService.currentUser != null
        ? const MainNavigation()
        : const LoginInScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => targetScreen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasGlobalBg =
        context.findAncestorWidgetOfExactType<GradientBackground>() != null;

    final content = SafeArea(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final glow = _glowAnim.value;
          final titleOpacity = _textAnim.value.clamp(0.0, 1.0);
          final taglineOpacity = _taglineAnim.value.clamp(0.0, 1.0);

          return Column(
            children: [
              const Spacer(flex: 3),

              // Center animated logo mark
              Transform.scale(
                scale: _logoScale.value.clamp(0.0, 1.25),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color:
                            AppColors.primary.withValues(alpha: 0.45 * glow),
                        blurRadius: 36 * glow,
                        spreadRadius: 6 * glow,
                      ),
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.25 * glow),
                        blurRadius: 54 * glow,
                        spreadRadius: 2 * glow,
                      ),
                    ],
                  ),
                  child: EduFlowLogo(
                    size: 120,
                    book: _bookAnim.value,
                    wave: _waveAnim.value,
                    dot: _dotAnim.value,
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // Brand Title ("Edu" white + "Flow" gradient, forced LTR)
              Opacity(
                opacity: titleOpacity,
                child: Transform.translate(
                  offset: Offset(0, (1.0 - titleOpacity) * 18),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      textDirection: TextDirection.ltr,
                      children: [
                        Text('Edu', style: _brandTextStyle),
                        ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primaryLight,
                              AppColors.accent,
                            ],
                          ).createShader(bounds),
                          child: Text('Flow', style: _brandTextStyle),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Arabic tagline
              Opacity(
                opacity: taglineOpacity,
                child: Text(
                  'تعلّم بانسيابية',
                  style: _taglineTextStyle,
                ),
              ),

              const Spacer(flex: 3),

              // Thin progress bar at bottom
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(48, 0, 48, 28),
                child: GradientProgressBar(
                  value: _controller.value,
                  height: 4,
                  borderRadius: 4,
                ),
              ),
            ],
          );
        },
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: hasGlobalBg ? content : GradientBackground(child: content),
    );
  }
}
