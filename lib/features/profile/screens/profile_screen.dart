import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_progress_bar.dart';
import '../../../core/widgets/interactive_tile.dart';
import '../../auth/services/auth_service.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../../certificates/screens/certificates_screen.dart';
import '../../certificates/services/certificate_service.dart';
import '../../quiz/services/quiz_service.dart';
import '../../settings/screens/settings_screen.dart';
import '../services/profile_service.dart';
import 'my_courses_screen.dart';
import 'my_quizzes_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;

  // Profile data from Supabase
  int _coursesCount = 0;
  int _certificatesCount = 0;
  double _learningHours = 0;
  List<Map<String, dynamic>> _skills = [];
  List<Map<String, dynamic>> _certificates = [];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final results = await Future.wait([
      ProfileService.getEnrolledCoursesCount(),
      CertificateService.getCertificates(),
      ProfileService.getUserSkills(),
      ProfileService.getTotalLearningHours(),
    ]);

    if (!mounted) return;
    setState(() {
      _coursesCount = results[0] as int;
      _certificates = results[1] as List<Map<String, dynamic>>;
      _certificatesCount = _certificates.length;
      _skills = results[2] as List<Map<String, dynamic>>;
      _learningHours = results[3] as double;
      _isLoading = false;
    });
  }

  String get _userName {
    final user = AuthService.currentUser;
    if (user == null) return 'مستخدم';
    final meta = user.userMetadata;
    if (meta != null && meta['full_name'] != null) {
      return meta['full_name'].toString();
    }
    // Fallback: derive from email
    final email = user.email ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'مستخدم';
  }

  String get _userEmail {
    return AuthService.currentUser?.email ?? '';
  }

  String get _userInitial {
    final name = _userName;
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: AppNotifier.instance.textDirection,
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            AppStrings.logoutConfirmTitle,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            AppStrings.logoutConfirmMsg,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                AppStrings.cancel,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                AppStrings.logoutBtn,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      await AuthService.signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      }
    }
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
            body: SafeArea(
              bottom: false,
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryLight,
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsetsDirectional.fromSTEB(
                        0,
                        0,
                        0,
                        BottomNavBar.scrollBottomPadding(context),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildAvatar(),
                          const SizedBox(height: 14),
                          _buildUserInfo(),
                          const SizedBox(height: 8),
                          _buildProBadge(isArabic),
                          const SizedBox(height: 24),
                          _buildStatsRow(isArabic),
                          const SizedBox(height: 28),
                          _buildSkillsSection(isArabic),
                          const SizedBox(height: 28),
                          _buildCertificatesSection(isArabic),
                          const SizedBox(height: 28),
                          _buildNavTiles(isArabic),
                          const SizedBox(height: 20),
                          _buildLogoutButton(),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  // ─── Avatar ───────────────────────────────────────────
  Widget _buildAvatar() {
    return Center(
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppGradients.card,
          border: Border.all(
            color: AppColors.primaryLight.withValues(alpha: 0.55),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Text(
            _userInitial,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // ─── User Name & Email ────────────────────────────────
  Widget _buildUserInfo() {
    return Column(
      children: [
        Text(
          _userName,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _userEmail,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }

  // ─── EduFlow Pro Badge ────────────────────────────────
  Widget _buildProBadge(bool isArabic) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.workspace_premium_rounded,
            color: Color(0xFFFBBF24),
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            isArabic ? 'عضو EduFlow Pro' : 'EduFlow Pro Member',
            style: const TextStyle(
              color: AppColors.primaryLight,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Stats Row (3 cards) ──────────────────────────────
  Widget _buildStatsRow(bool isArabic) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              _coursesCount.toString(),
              isArabic ? 'كورس' : 'Courses',
              accent: Accents.myCourses,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyCoursesScreen()),
                ).then((_) => _loadProfileData());
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              _certificatesCount.toString(),
              isArabic ? 'شهادة' : 'Certificates',
              accent: Accents.certs,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CertificatesScreen()),
                ).then((_) => _loadProfileData());
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              _learningHours > 0
                  ? _learningHours.toInt().toString()
                  : QuizService.getAttempts().length.toString(),
              _learningHours > 0
                  ? (isArabic ? 'ساعة تعلم' : 'Hours')
                  : (isArabic ? 'اختبارات' : 'Quizzes'),
              accent: Accents.myQuizzes,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyQuizzesScreen()),
                ).then((_) => _loadProfileData());
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String value,
    String label, {
    required Color accent,
    VoidCallback? onTap,
  }) {
    return InteractiveTile(
      accent: accent,
      style: TileStyle.tilt,
      radius: 16,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      onTap: onTap,
      child: Builder(
        builder: (tileContext) {
          final isActive = InteractiveTileScope.isActive(tileContext);
          return Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  color: isActive ? accent : AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? accent.withValues(alpha: 0.9)
                      : AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── Skills Section (مهاراتي) ─────────────────────────
  Widget _buildSkillsSection(bool isArabic) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        borderRadius: 20,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.mySkills,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (_skills.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.rocket_launch_rounded,
                          size: 18,
                          color: AppColors.primaryLight,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            isArabic
                                ? 'لا توجد مهارات بعد، ابدأ التعلم الآن!'
                                : 'No skills yet, start learning today!',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._skills.map(
                  (skill) => _skillBar(
                    skill['name']?.toString() ?? '',
                    ((skill['percentage'] ?? 0) as num).toDouble(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _skillBar(String name, double percentage) {
    final normalized = (percentage / 100).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${percentage.toInt()}%',
                style: const TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          GradientProgressBar(value: normalized),
        ],
      ),
    );
  }

  // ─── Certificates Section (شهاداتي) ───────────────────
  Widget _buildCertificatesSection(bool isArabic) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.myCertificates,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CertificatesScreen(),
                    ),
                  ).then((_) => _loadProfileData());
                },
                child: Text(
                  AppStrings.viewAll,
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_certificates.isEmpty)
            GlassCard(
              padding: const EdgeInsets.all(24),
              borderRadius: 16,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isArabic ? 'لا توجد شهادات بعد' : 'No certificates yet',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._certificates.map((cert) => _certificateCard(cert, isArabic)),
        ],
      ),
    );
  }

  Widget _certificateCard(Map<String, dynamic> cert, bool isArabic) {
    final courseName =
        cert['course']?.toString() ?? cert['course_name']?.toString() ?? '';
    final certId = cert['id']?.toString() ?? cert['cert_id']?.toString() ?? '';
    final issuedAt =
        cert['issued_at']?.toString() ?? cert['created_at']?.toString() ?? '';
    String dateLabel = '';
    if (issuedAt.isNotEmpty) {
      try {
        final dt = DateTime.parse(issuedAt);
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
        dateLabel = 'صدرت في ${months[dt.month]} ${dt.year}';
      } catch (_) {
        dateLabel = '';
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        borderRadius: 16,
        child: Row(
          children: [
            // Icon
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.primaryLight,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            // Certificate info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    courseName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$dateLabel · $certId',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Download pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                isArabic ? 'تحميل' : 'Download',
                style: const TextStyle(
                  color: AppColors.primaryLight,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Navigation Tiles ─────────────────────────────────
  Widget _buildNavTiles(bool isArabic) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: 16,
        child: Column(
          children: [
            _navTile(
              icon: Icons.school_rounded,
              iconColor: Accents.myCourses,
              label: AppStrings.myCoursesBtn,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyCoursesScreen()),
                ).then((_) => _loadProfileData());
              },
            ),
            _divider(),
            _navTile(
              icon: Icons.workspace_premium_rounded,
              iconColor: Accents.certs,
              label: AppStrings.myCertificatesBtn,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CertificatesScreen()),
                ).then((_) => _loadProfileData());
              },
            ),
            _divider(),
            _navTile(
              icon: Icons.quiz_rounded,
              iconColor: Accents.myQuizzes,
              label: AppStrings.myQuizzesBtn,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyQuizzesScreen()),
                ).then((_) => _loadProfileData());
              },
            ),
            _divider(),
            _navTile(
              icon: Icons.settings_rounded,
              iconColor: Accents.settings,
              label: AppStrings.settingsBtn,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SettingsScreen(showBottomBar: false),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _navTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return InteractiveTile(
      accent: iconColor,
      style: TileStyle.slide,
      radius: 14,
      showSurface: false,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Builder(
        builder: (tileContext) {
          final isActive = InteractiveTileScope.isActive(tileContext);
          return Row(
            children: [
              AccentIcon(
                icon: icon,
                baseColor: iconColor,
                accent: iconColor,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isActive ? iconColor : AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: isActive ? iconColor : AppColors.textSecondary,
                size: 16,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(color: AppColors.border, height: 1),
    );
  }

  // ─── Logout Button ────────────────────────────────────
  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InteractiveTile(
        accent: Accents.logout,
        style: TileStyle.slide,
        radius: 16,
        padding: const EdgeInsets.symmetric(vertical: 14),
        onTap: _signOut,
        child: Builder(
          builder: (tileContext) {
            final isActive = InteractiveTileScope.isActive(tileContext);
            final color = isActive ? Accents.logout : AppColors.danger;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AccentIcon(
                  icon: Icons.logout_rounded,
                  baseColor: AppColors.danger,
                  accent: Accents.logout,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  AppStrings.logoutBtn,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
