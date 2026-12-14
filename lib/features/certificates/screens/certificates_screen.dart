import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/interactive_tile.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../core/widgets/staggered_entrance.dart';
import '../../auth/services/auth_service.dart';
import '../../navigation/screens/main_navigation.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../../progress/widgets/official_brand_icon.dart';
import '../services/certificate_service.dart';

class CertificatesScreen extends StatefulWidget {
  final String? initialCourseTitle;

  const CertificatesScreen({super.key, this.initialCourseTitle});

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _certificates = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadCertificates();
  }

  Future<void> _loadCertificates() async {
    final certs = await CertificateService.getCertificates();
    if (!mounted) return;
    setState(() {
      _certificates = certs;
      _isLoading = false;
      if (widget.initialCourseTitle != null) {
        final index = _certificates.indexWhere(
          (c) => (c['course']?.toString() ?? '') == widget.initialCourseTitle,
        );
        if (index != -1) {
          _selectedIndex = index;
        }
      }
    });
  }

  String get _currentStudentName {
    if (_certificates.isNotEmpty && _selectedIndex < _certificates.length) {
      final s = _certificates[_selectedIndex]['student']?.toString();
      if (s != null && s.isNotEmpty) return s;
    }
    final user = AuthService.currentUser;
    final meta = user?.userMetadata;
    if (meta != null && meta['full_name'] != null) {
      return meta['full_name'].toString();
    }
    final email = user?.email ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'أحمد محمد';
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return 'أكتوبر 2026';
    try {
      final dt = DateTime.parse(rawDate);
      const months = [
        '',
        'يناير',
        'فبراير',
        'مارس',
        'أبريل',
        'مايو',
        'يونيو',
        'يوليو',
        'أغسطس',
        'سبتمبر',
        'أكتوبر',
        'نوفمبر',
        'ديسمبر',
      ];
      final monthName = dt.month >= 1 && dt.month <= 12
          ? months[dt.month]
          : 'أكتوبر';
      return '$monthName ${dt.year}';
    } catch (_) {
      return 'أكتوبر 2026';
    }
  }

  String _formatCertId(dynamic rawId, int index) {
    if (rawId == null) {
      return 'EF-2026-${(480 + index).toString().padLeft(4, '0')}';
    }
    final s = rawId.toString();
    if (s.startsWith('EF-')) return s;
    return 'EF-2026-${s.padLeft(4, '0')}';
  }

  void _showFeedback(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        final isArabic = AppNotifier.instance.isArabic;

        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            bottomNavigationBar: BottomNavBar(
              currentIndex: 4, // "حسابي" is active as in SCREEN 11 design
              onTap: (index) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MainNavigation(initialIndex: index),
                  ),
                  (_) => false,
                );
              },
            ),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildAppBar(context, isArabic),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryLight,
                            ),
                          )
                        : _certificates.isEmpty
                        ? _buildEmptyState(isArabic)
                        : _buildCertificatesContent(isArabic),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── Top App Bar ──────────────────────────────────────
  Widget _buildAppBar(BuildContext context, bool isArabic) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button
          AnimatedTapIcon(
            icon: Icons.arrow_back_rounded,
            size: 20,
            useSurface: true,
            borderRadius: 22,
            tooltip: isArabic ? 'رجوع' : 'Back',
            onTap: () => Navigator.canPop(context)
                ? Navigator.pop(context)
                : Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainNavigation(initialIndex: 4),
                    ),
                  ),
          ),

          // Title
          Text(
            AppStrings.myCertificates,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          // Share Button
          AnimatedTapIcon(
            icon: Icons.share_rounded,
            size: 20,
            useSurface: true,
            borderRadius: 22,
            tooltip: isArabic ? 'مشاركة' : 'Share',
            onTap: () => _showFeedback(
              isArabic
                  ? 'تم نسخ رابط الشهادة للمشاركة'
                  : 'Certificate link copied',
            ),
          ),
        ],
      ),
    );
  }

  // ─── Main Content when Certificates Exist ─────────────
  Widget _buildCertificatesContent(bool isArabic) {
    final currentCert = _certificates[_selectedIndex];
    final courseTitle =
        currentCert['course']?.toString() ?? 'JavaScript المتقدم';
    final certId = _formatCertId(currentCert['id'], _selectedIndex);
    final dateStr = _formatDate(currentCert['issued_at']?.toString());

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsetsDirectional.fromSTEB(
        16,
        6,
        16,
        BottomNavBar.scrollBottomPadding(context),
      ),
      children: [
        // 1. Certificate Preview Card (Top Banner)
        _buildCertificateCard(
          courseTitle: courseTitle,
          studentName: _currentStudentName,
          certId: certId,
          dateStr: dateStr,
          isArabic: isArabic,
        ),
        const SizedBox(height: 16),

        // 2. Action Buttons (تحميل PDF | مشاركة LinkedIn)
        _buildActionButtons(courseTitle),
        const SizedBox(height: 24),

        // 3. Section Header: "كل الشهادات" with Badge Count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.surfacePurple,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderStrong),
              ),
              child: Text(
                '${_certificates.length}',
                style: const TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              AppStrings.allCertificates,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 4. List of Certificates
        for (int i = 0; i < _certificates.length; i++) ...[
          StaggeredEntrance(
            index: i,
            child: _buildCertificateListItem(i),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  // ─── Certificate Visual Card (Top) ────────────────────
  Widget _buildCertificateCard({
    required String courseTitle,
    required String studentName,
    required String certId,
    required String dateStr,
    required bool isArabic,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: AppGradients.card,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: CustomPaint(
          painter: _DashedRRectPainter(
            color: Colors.white.withValues(alpha: 0.38),
            radius: 14,
            strokeWidth: 1.3,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              children: [
                // Certificate Header
                Text(
                  'C E R T I F I C A T E   O F   C O M P L E T I O N',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),

                // Gold Medal with Blue Ribbon
                const GoldMedalRibbonWidget(size: 60),
                const SizedBox(height: 10),

                // "تشهد منصة EduFlow بأن"
                Text(
                  AppStrings.certCertifies,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),

                // Student Name
                Text(
                  studentName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // "أتم بنجاح كورس"
                Text(
                  AppStrings.certHasCompleted,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),

                // Course Name
                Text(
                  courseTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Footer: ID and Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ID: $certId',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Action Buttons (تحميل PDF | مشاركة LinkedIn) ──────
  Widget _buildActionButtons(String courseTitle) {
    return Row(
      children: [
        // مشاركة LinkedIn Button
        Expanded(
          child: PressableScale(
            onTap: () => _showFeedback(AppStrings.certLinkedInReady),
            borderRadius: 14,
            child: const GlassCard(
              padding: EdgeInsets.symmetric(vertical: 13),
              borderRadius: 14,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.share_rounded,
                    color: AppColors.textPrimary,
                    size: 17,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'مشاركة LinkedIn',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // تحميل PDF Button
        Expanded(
          child: GradientButton(
            onPressed: () => _showFeedback(AppStrings.certPdfDownloaded),
            borderRadius: 14,
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.download_rounded,
                  color: AppColors.textPrimary,
                  size: 18,
                ),
                SizedBox(width: 6),
                Text(
                  'تحميل PDF',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── List Item for Each Certificate ───────────────────
  Widget _buildCertificateListItem(int index) {
    final cert = _certificates[index];
    final isSelected = index == _selectedIndex;
    final courseTitle = cert['course']?.toString() ?? '';
    final dateStr = _formatDate(cert['issued_at']?.toString());
    final accent = Accents.forCourse(title: courseTitle, category: courseTitle);

    return InteractiveTile(
      accent: accent,
      style: TileStyle.lift,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      baseColor: isSelected
          ? AppColors.surfacePurple.withValues(alpha: 0.85)
          : AppColors.surface.withValues(alpha: 0.8),
      baseBorderColor: isSelected ? AppColors.primaryLight : AppColors.border,
      borderWidth: isSelected ? 1.5 : 1,
      onTap: () => setState(() => _selectedIndex = index),
      child: Builder(
        builder: (tileContext) {
          final isActive = InteractiveTileScope.isActive(tileContext);
          return Row(
            children: [
              // Course Brand Icon
              OfficialBrandIcon(
                title: courseTitle,
                category: courseTitle,
                size: 42,
              ),
              const SizedBox(width: 12),

              // Course Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      courseTitle,
                      style: TextStyle(
                        color: isActive ? accent : AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$dateStr · موثقة',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // "عرض" Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (isActive
                          ? accent.withValues(alpha: 0.22)
                          : AppColors.surfacePurple),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'عرض',
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.textPrimary
                        : (isActive ? accent : AppColors.primaryLight),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── Empty State (When no certificates yet) ────────────
  Widget _buildEmptyState(bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.surfacePurple,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderStrong),
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.primaryLight,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.noCertificatesYet,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.noCertificatesPrompt,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const MainNavigation(initialIndex: 1), // Courses tab
                  ),
                  (_) => false,
                );
              },
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.school_rounded,
                    color: AppColors.textPrimary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.browseCoursesBtn,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    const dashLength = 6.0;
    const gapLength = 4.5;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Gold Medal with Blue Ribbon (Matching SCREEN 11 design)
class GoldMedalRibbonWidget extends StatelessWidget {
  final double size;

  const GoldMedalRibbonWidget({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.1,
      child: CustomPaint(painter: _MedalPainter()),
    );
  }
}

class _MedalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Blue Ribbon Stripes (Left and Right)
    final ribbonPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        colors: [Color(0xFF60A5FA), Color(0xFF2563EB), Color(0xFF1D4ED8)],
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.5));

    // Left ribbon fold
    final leftRibbon = Path()
      ..moveTo(w * 0.40, h * 0.05)
      ..lineTo(w * 0.25, h * 0.40)
      ..lineTo(w * 0.42, h * 0.40)
      ..lineTo(w * 0.48, h * 0.15)
      ..close();
    canvas.drawPath(leftRibbon, ribbonPaint);

    // Right ribbon fold
    final rightRibbon = Path()
      ..moveTo(w * 0.60, h * 0.05)
      ..lineTo(w * 0.75, h * 0.40)
      ..lineTo(w * 0.58, h * 0.40)
      ..lineTo(w * 0.52, h * 0.15)
      ..close();
    canvas.drawPath(rightRibbon, ribbonPaint);

    // 2. Gold Medallion Outer Circle
    final medalCenter = Offset(w * 0.5, h * 0.58);
    final medalRadius = w * 0.32;

    // Outer glow
    final glowPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFFBBF24).withValues(alpha: 0.3),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: medalCenter, radius: medalRadius * 1.4),
          );
    canvas.drawCircle(medalCenter, medalRadius * 1.4, glowPaint);

    // Gold Outer Rim
    final goldOuterPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFF3B0),
          Color(0xFFFBBF24),
          Color(0xFFF59E0B),
          Color(0xFFD97706),
        ],
      ).createShader(Rect.fromCircle(center: medalCenter, radius: medalRadius));
    canvas.drawCircle(medalCenter, medalRadius, goldOuterPaint);

    // Gold Inner Inset Ring
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = const Color(0xFFB45309).withValues(alpha: 0.6);
    canvas.drawCircle(medalCenter, medalRadius * 0.82, ringPaint);

    // Gold Inner Fill
    final goldInnerPaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFDE68A), Color(0xFFFBBF24), Color(0xFFF59E0B)],
          ).createShader(
            Rect.fromCircle(center: medalCenter, radius: medalRadius * 0.75),
          );
    canvas.drawCircle(medalCenter, medalRadius * 0.75, goldInnerPaint);

    // Embossed Star on Medal
    final starPaint = Paint()
      ..color = const Color(0xFFD97706).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    final starPath = Path()
      ..moveTo(medalCenter.dx, medalCenter.dy - 6.5)
      ..lineTo(medalCenter.dx + 2, medalCenter.dy - 2)
      ..lineTo(medalCenter.dx + 6.5, medalCenter.dy - 2)
      ..lineTo(medalCenter.dx + 3, medalCenter.dy + 1.5)
      ..lineTo(medalCenter.dx + 4.5, medalCenter.dy + 6)
      ..lineTo(medalCenter.dx, medalCenter.dy + 3)
      ..lineTo(medalCenter.dx - 4.5, medalCenter.dy + 6)
      ..lineTo(medalCenter.dx - 3, medalCenter.dy + 1.5)
      ..lineTo(medalCenter.dx - 6.5, medalCenter.dy - 2)
      ..lineTo(medalCenter.dx - 2, medalCenter.dy - 2)
      ..close();
    canvas.drawPath(starPath, starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
