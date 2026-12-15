import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../models/course_model.dart';
import '../services/course_service.dart';
import '../services/favorites_service.dart';
import 'lesson_player_screen.dart';

class CourseDetailsScreen extends StatefulWidget {
  final CourseModel? course;

  const CourseDetailsScreen({super.key, this.course});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  bool isFavorite = false;
  bool _didInitFavorite = false;
  int selectedTab = 0; // 0: الوصف, 1: المحتوى, 2: التعليقات
  List<Map<String, dynamic>> _lessons = [];
  bool _loadingLessons = true;

  @override
  void initState() {
    super.initState();
    _fetchRealLessons();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitFavorite) {
      _didInitFavorite = true;
      final course = _resolveCourse(context);
      isFavorite = FavoritesService.isFavoriteSync(course.id);
      _loadFavoriteState(course.id);
    }
  }

  Future<void> _loadFavoriteState(int courseId) async {
    final fav = await FavoritesService.isFavorite(courseId);
    if (!mounted) return;
    if (fav != isFavorite) {
      setState(() => isFavorite = fav);
    }
  }

  Future<void> _fetchRealLessons() async {
    final cId = widget.course?.id ?? 1;
    final list = await CourseService.fetchLessons(cId);
    if (!mounted) return;
    setState(() {
      _lessons = list;
      _loadingLessons = false;
    });
  }

  final whatYouWillLearn = const [
    'بناء تطبيقات موبايل متكاملة من الصفر باحترافية',
    'تصميم واجهات مستخدم عصرية ومتجاوبة مع كل الشاشات',
    'التعامل مع البيانات وإدارة الحالة State Management',
    'رفع التطبيق على المتاجر وتجهيزه للاستخدام الفعلي',
  ];

  final requirements = const [
    'جهاز كمبيوتر أو لابتوب بمواصفات متوسطة',
    'أساسيات بسيطة في البرمجة (يفضل، وليس شرطاً)',
    'الرغبة في التطبيق العملي وبناء مشاريع حقيقية',
  ];

  final courseLessons = const [
    {
      'title': '01. مقدمة عن الكورس وأدوات العمل',
      'duration': '10:30',
      'isCompleted': true,
    },
    {
      'title': '02. أساسيات بناء الواجهات Widgets',
      'duration': '18:45',
      'isCompleted': true,
    },
    {
      'title': '03. إدارة الحالة State Management',
      'duration': '22:15',
      'isCompleted': false,
    },
    {
      'title': '04. التعامل مع التنقل بين الشاشات Navigation',
      'duration': '15:00',
      'isCompleted': false,
    },
    {
      'title': '05. ربط التطبيق بقاعدة البيانات',
      'duration': '25:40',
      'isCompleted': false,
    },
  ];

  final reviews = const [
    {
      'name': 'سارة محمود',
      'rating': 5.0,
      'date': 'منذ يومين',
      'comment':
          'شرح مبسط جداً ومنظم، التطبيق العملي في كل درس فرق معايا كتير.',
    },
    {
      'name': 'كريم طارق',
      'rating': 4.8,
      'date': 'منذ أسبوع',
      'comment':
          'محتوى ممتاز ومغطي كل الأساسيات اللي محتاجها عشان أبدأ أعمل مشاريع لوحدي.',
    },
  ];

  CourseModel _resolveCourse(BuildContext context) {
    if (widget.course != null) return widget.course!;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is CourseModel) return args;
    return const CourseModel(
      id: 1,
      title: 'Flutter Development',
      instructor: 'Ahmed Ali',
      category: 'Programming',
      rating: 4.8,
      level: 'Beginner',
      hours: 30,
      lessons: 30,
      progress: 0,
      description: 'كورس برمجة متكامل من الصفر حتى الاحتراف',
    );
  }

  void _openPlayer(CourseModel course, {int lessonIndex = 0}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LessonPlayerScreen(course: course, initialLessonIndex: lessonIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = _resolveCourse(context);

    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        final isArabic = AppNotifier.instance.isArabic;

        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              leading: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Center(
                  child: AnimatedTapIcon(
                    icon: Icons.arrow_back_rounded,
                    size: 18,
                    useSurface: true,
                    borderRadius: 14,
                    tooltip: isArabic ? 'رجوع' : 'Back',
                    onTap: () => Navigator.maybePop(context),
                  ),
                ),
              ),
              title: Text(
                AppStrings.courseDetails,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Center(
                    child: AnimatedTapIcon(
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: isFavorite ? AppColors.accent : Colors.white70,
                      pressedColor:
                          isFavorite ? AppColors.accent : AppColors.primaryLight,
                      useSurface: true,
                      borderRadius: 14,
                      tooltip: isArabic ? 'المفضلة' : 'Favorite',
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final newState =
                            await FavoritesService.toggleFavorite(course.id);
                        if (!mounted) return;
                        setState(() {
                          isFavorite = newState;
                        });
                        messenger
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                isFavorite
                                    ? (isArabic
                                        ? 'تمت إضافة الكورس إلى المفضلة'
                                        : 'Course added to favorites')
                                    : (isArabic
                                        ? 'تمت إزالة الكورس من المفضلة'
                                        : 'Course removed from favorites'),
                              ),
                              backgroundColor: AppColors.primary,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                      },
                    ),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Preview banner
                        GestureDetector(
                          onTap: () => _openPlayer(course),
                          child: Container(
                            height: 190,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: AppGradients.card,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.28),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                PositionedDirectional(
                                  top: 14,
                                  start: 14,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      course.category,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.22),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 34,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        isArabic ? 'معاينة الكورس' : 'Course Preview',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // العنوان والتقييم والمحاضر والساعات
                        Text(
                          course.title,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 14,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFBBF24),
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${course.rating}',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.person_outline_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  course.instructor,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  color: AppColors.primary,
                                  size: 17,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${course.hours} ساعة',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // 3 تبويبات تتغير عند الضغط (الوصف - المحتوى - التعليقات)
                        GlassCard(
                          padding: const EdgeInsets.all(4),
                          borderRadius: 14,
                          child: Row(
                            children: [
                              _buildTabButton(
                                isArabic ? 'الوصف' : 'Overview',
                                0,
                              ),
                              _buildTabButton(
                                isArabic ? 'المحتوى' : 'Curriculum',
                                1,
                              ),
                              _buildTabButton(
                                isArabic ? 'التعليقات' : 'Reviews',
                                2,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        if (selectedTab == 0) _buildDescriptionTab(course),
                        if (selectedTab == 1) _buildContentTab(course),
                        if (selectedTab == 2) _buildReviewsTab(),
                      ],
                    ),
                  ),
                ),

                // زرار ابدأ التعلم الآن يوديكي للمشغل
                Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.8),
                    border: const Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: GradientButton(
                      onPressed: () => _openPlayer(course),
                      height: 50,
                      child: Center(
                        child: Text(
                          AppStrings.startLearning,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDescriptionTab(CourseModel course) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${course.description} في هذا الكورس ستتعلم خطوة بخطوة كيفية بناء تطبيقات احترافية بأسلوب عملي مبسط.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            _buildStatCard(
              Icons.play_lesson_rounded,
              '${course.lessons}',
              'درس',
            ),
            const SizedBox(width: 10),
            _buildStatCard(Icons.schedule_rounded, '${course.hours}', 'ساعة'),
            const SizedBox(width: 10),
            _buildStatCard(Icons.star_rounded, '${course.rating}', 'التقييم'),
          ],
        ),
        const SizedBox(height: 14),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildBadge(
              Icons.signal_cellular_alt_rounded,
              'المستوى: ${course.level}',
            ),
            _buildBadge(Icons.language_rounded, 'اللغة: العربية'),
            _buildBadge(Icons.workspace_premium_rounded, 'شهادة إتمام'),
          ],
        ),
        const SizedBox(height: 20),

        Text(
          'ماذا ستتعلم؟',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: whatYouWillLearn.map((point) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 12,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        point,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),

        Text(
          'المحاضر',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 16,
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                child: Text(
                  course.instructor.isNotEmpty ? course.instructor[0] : 'M',
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.instructor,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'مدرب معتمد في مجال ${course.category}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Text(
          'المتطلبات',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...requirements.map(
          (req) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 7, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    req,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(IconData icon, String value, String label) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        borderRadius: 14,
        child: Column(
          children: [
            Icon(icon, color: AppColors.primaryLight, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primaryLight),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentTab(CourseModel course) {
    if (_loadingLessons) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_lessons.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'لا توجد دروس متاحة حالياً لهذا الكورس',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: _lessons.asMap().entries.map((entry) {
        final index = entry.key;
        final lesson = entry.value;
        final durationMin = lesson['duration_min'] ?? 10;
        final title = lesson['title']?.toString() ?? 'الدرس ${index + 1}';
        final section = lesson['section']?.toString() ?? 'القسم 1';

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            borderRadius: 14,
            onTap: () => _openPlayer(course, lessonIndex: index),
            child: ListTile(
              leading: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.primaryLight,
                  size: 20,
                ),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '$section · $durationMin دقيقة',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReviewsTab() {
    return Column(
      children: reviews.map((review) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(
            padding: const EdgeInsets.all(14),
            borderRadius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                      child: Text(
                        (review['name'] as String)[0],
                        style: const TextStyle(
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review['name'] as String,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            review['date'] as String,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
                        const SizedBox(width: 3),
                        Text(
                          '${review['rating']}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  review['comment'] as String,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
