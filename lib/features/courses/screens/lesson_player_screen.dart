import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../models/course_model.dart';
import '../../progress/services/user_progress_service.dart';
import '../../quiz/screens/quiz_screen.dart';
import '../services/course_service.dart';
import '../widgets/course_video_player.dart';

class LessonPlayerScreen extends StatefulWidget {
  final CourseModel? course;
  final int initialLessonIndex;

  const LessonPlayerScreen({
    super.key,
    this.course,
    this.initialLessonIndex = 2,
  });

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  static const List<String> sampleLessonVideos = [
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    'https://vjs.zencdn.net/v/oceans.mp4',
    'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/friday.mp4',
  ];

  bool isPlaying = true;
  bool isSaved = false;
  double videoProgress = 0.0;
  int currentLessonIndex = 0;
  bool _loadingLessons = true;
  final TextEditingController _notesController = TextEditingController();
  List<Map<String, dynamic>> sectionLessons = [];

  @override
  void initState() {
    super.initState();
    currentLessonIndex = widget.initialLessonIndex;
    _fetchRealLessons();
  }

  Future<void> _fetchRealLessons() async {
    final cId = widget.course?.id ?? 1;
    final list = await CourseService.fetchLessons(cId);
    final completedIds = await UserProgressService.getCompletedLessons(cId);

    if (!mounted) return;
    setState(() {
      if (list.isNotEmpty) {
        sectionLessons = list.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final lessonId = (item['id'] as num?)?.toInt() ?? (i + 1);
          final isCompleted = completedIds.contains(lessonId);
          final dur = item['duration_min'] ?? 10;
          final customUrl = item['video_url']?.toString();
          return {
            'id': lessonId,
            'title': item['title']?.toString() ?? 'الدرس ${i + 1}',
            'section': item['section']?.toString() ?? 'القسم 1',
            'duration': '$dur:00',
            'status': isCompleted ? 'completed' : 'uncompleted',
            'video_url': (customUrl != null && customUrl.isNotEmpty)
                ? customUrl
                : sampleLessonVideos[i % sampleLessonVideos.length],
          };
        }).toList();

        final firstUncompleted = sectionLessons.indexWhere(
          (l) => l['status'] != 'completed',
        );
        if (firstUncompleted != -1) {
          currentLessonIndex = firstUncompleted;
          sectionLessons[currentLessonIndex]['status'] = 'current';
        } else if (sectionLessons.isNotEmpty) {
          currentLessonIndex = sectionLessons.length - 1;
          sectionLessons[currentLessonIndex]['status'] = 'current';
        }
      } else {
        sectionLessons = [
          {
            'id': 1,
            'title': 'الدرس 01: مقدمة شاملة وخريطة المسار',
            'section': 'القسم 1: الأساسيات والمفاهيم',
            'duration': '10:00',
            'status': completedIds.contains(1) ? 'completed' : 'current',
            'video_url': sampleLessonVideos[0],
          },
          {
            'id': 2,
            'title': 'الدرس 02: تهيئة بيئة العمل وبناء التطبيق الأول',
            'section': 'القسم 1: الأساسيات والمفاهيم',
            'duration': '15:00',
            'status': completedIds.contains(2) ? 'completed' : 'uncompleted',
            'video_url': sampleLessonVideos[1],
          },
          {
            'id': 3,
            'title': 'الدرس 03: تصميم الواجهات الحديثة Glassmorphic UI',
            'section': 'القسم 2: الواجهات المتقدمة',
            'duration': '18:00',
            'status': completedIds.contains(3) ? 'completed' : 'uncompleted',
            'video_url': sampleLessonVideos[2],
          },
          {
            'id': 4,
            'title': 'الدرس 04: إدارة الحالة والربط مع السيرفر',
            'section': 'القسم 2: الواجهات المتقدمة',
            'duration': '22:00',
            'status': completedIds.contains(4) ? 'completed' : 'uncompleted',
            'video_url': sampleLessonVideos[3],
          },
          {
            'id': 5,
            'title': 'الدرس 05: بناء المشروع النهائي وإطلاقه للإنتاج',
            'section': 'القسم 3: الإنتاج والإطلاق',
            'duration': '25:00',
            'status': completedIds.contains(5) ? 'completed' : 'uncompleted',
            'video_url': sampleLessonVideos[4],
          },
        ];
        if (currentLessonIndex >= sectionLessons.length) {
          currentLessonIndex = 0;
        }
      }
      _loadingLessons = false;
    });
  }

  Future<void> _markCurrentLessonCompleted() async {
    if (sectionLessons.isEmpty) return;
    final course = _resolveCourse(context);
    final lessonId =
        sectionLessons[currentLessonIndex]['id'] as int? ??
        (currentLessonIndex + 1);

    setState(() {
      sectionLessons[currentLessonIndex]['status'] = 'completed';
    });

    await UserProgressService.markLessonCompleted(
      courseId: course.id,
      lessonId: lessonId,
      totalLessons: sectionLessons.length,
      courseTitle: course.title,
    );

    _showSnackMessage(
      AppNotifier.instance.isArabic
          ? 'تم حفظ إكمال الدرس في حسابك بنجاح'
          : 'Lesson completion saved to your account',
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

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

  void _showSnackMessage(String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primaryDark,
      ),
    );
  }

  Future<void> _goToNextLesson() async {
    final course = _resolveCourse(context);
    final lessonId = sectionLessons.isNotEmpty
        ? (sectionLessons[currentLessonIndex]['id'] as int? ??
              (currentLessonIndex + 1))
        : 1;

    // Save lesson progress in Supabase
    await UserProgressService.markLessonCompleted(
      courseId: course.id,
      lessonId: lessonId,
      totalLessons: sectionLessons.length,
      courseTitle: course.title,
    );

    if (currentLessonIndex < sectionLessons.length - 1) {
      setState(() {
        sectionLessons[currentLessonIndex]['status'] = 'completed';
        currentLessonIndex++;
        sectionLessons[currentLessonIndex]['status'] = 'current';
        videoProgress = 0.0;
        isPlaying = true;
      });
      _showSnackMessage(
        AppNotifier.instance.isArabic
            ? 'تم حفظ إكمال الدرس والانتقال إلى ${sectionLessons[currentLessonIndex]['title']}'
            : 'Lesson saved! Moving to ${sectionLessons[currentLessonIndex]['title']}',
      );
    } else {
      setState(() {
        sectionLessons[currentLessonIndex]['status'] = 'completed';
      });
      _onCourseCompleted();
    }
  }

  void _onCourseCompleted() async {
    final course = _resolveCourse(context);
    final lessonId = sectionLessons.isNotEmpty
        ? (sectionLessons[currentLessonIndex]['id'] as int? ??
              (currentLessonIndex + 1))
        : 1;

    // Mark 100% course completed in Supabase
    await UserProgressService.markLessonCompleted(
      courseId: course.id,
      lessonId: lessonId,
      totalLessons: sectionLessons.length,
      courseTitle: course.title,
    );

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: AppNotifier.instance.textDirection,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: const Border(
              top: BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.2),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: const Icon(
                  Icons.quiz_rounded,
                  color: Color(0xFFFBBF24),
                  size: 42,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'أحسنت! أتممت جميع الدروس 🎉',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'لقد أنهيت 100% من دروس كورس (${course.title}).\nللحصول على شهادتك المعتمدة وتوثيقها، يتبقى لك خطوة أخيرة: اجتياز الاختبار النهائي بنجاح.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        AppStrings.close,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: GradientButton(
                      height: 48,
                      borderRadius: 14,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                QuizScreen(courseName: course.title),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.assignment_turned_in_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'بدء الاختبار النهائي 📝',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = _resolveCourse(context);

    final isArabic = AppNotifier.instance.isArabic;

    if (_loadingLessons) {
      return Directionality(
        textDirection: AppNotifier.instance.textDirection,
        child: const Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: CircularProgressIndicator(color: AppColors.primaryLight),
          ),
        ),
      );
    }

    final currentLesson = sectionLessons[currentLessonIndex];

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
            course.title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Real Video Player
                    CourseVideoPlayer(
                      key: ValueKey(
                        currentLesson['video_url'] ?? currentLessonIndex,
                      ),
                      videoUrl:
                          currentLesson['video_url'] ?? sampleLessonVideos[0],
                      title: currentLesson['title'],
                      onVideoFinished: () {
                        _goToNextLesson();
                      },
                    ),
                    const SizedBox(height: 16),

                    Text(
                      currentLesson['title'] ?? '',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentLesson['section'] ?? '',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3 أزرار (تحميل، اسأل المحاضر، حفظ)
                    Row(
                      children: [
                        _buildActionButton(
                          icon: Icons.download_rounded,
                          label: 'تحميل',
                          onTap: () => _showSnackMessage(
                            'جاري تحميل الدرس للمشاهدة بدون إنترنت...',
                          ),
                        ),
                        const SizedBox(width: 10),
                        _buildActionButton(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'اسأل المحاضر',
                          onTap: () => _showSnackMessage(
                            'تم فتح نافذة التواصل مع المحاضر ${course.instructor}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        _buildActionButton(
                          icon: isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          label: isSaved
                              ? (isArabic ? 'محفوظ' : 'Saved')
                              : (isArabic ? 'حفظ' : 'Save'),
                          isActive: isSaved,
                          onTap: () {
                            setState(() => isSaved = !isSaved);
                            _showSnackMessage(
                              isSaved
                                  ? (isArabic
                                        ? 'تم حفظ الدرس في قائمة المحفوظات'
                                        : 'Lesson saved')
                                  : (isArabic
                                        ? 'تمت إزالة الدرس من المحفوظات'
                                        : 'Lesson removed from saved'),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        _buildActionButton(
                          icon: Icons.check_circle_rounded,
                          label: isArabic ? 'أكملت الدرس' : 'Complete',
                          isActive: currentLesson['status'] == 'completed',
                          onTap: _markCurrentLessonCompleted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // دروس القسم
                    Text(
                      isArabic ? 'دروس القسم' : 'Curriculum Lessons',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...sectionLessons.asMap().entries.map((entry) {
                      final index = entry.key;
                      final lesson = entry.value;
                      final String status = lesson['status'] ?? 'locked';
                      final bool isCompleted = status == 'completed';
                      final bool isCurrent = status == 'current';
                      final bool isLocked = status == 'locked';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 14,
                          color: isCurrent
                              ? AppColors.primary.withValues(alpha: 0.16)
                              : null,
                          borderColor: isCurrent ? AppColors.primary : null,
                          borderWidth: isCurrent ? 1.5 : 1,
                          onTap: () {
                            setState(() {
                              for (int i = 0; i < sectionLessons.length; i++) {
                                if (sectionLessons[i]['status'] == 'current') {
                                  sectionLessons[i]['status'] = 'uncompleted';
                                }
                              }
                              currentLessonIndex = index;
                              if (sectionLessons[index]['status'] !=
                                  'completed') {
                                sectionLessons[index]['status'] = 'current';
                              }
                            });
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: isCompleted
                                      ? AppColors.success.withValues(
                                          alpha: 0.15,
                                        )
                                      : isCurrent
                                      ? AppColors.primary
                                      : Colors.white10,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isCompleted
                                      ? Icons.check_circle_rounded
                                      : isCurrent
                                      ? Icons.play_arrow_rounded
                                      : Icons.lock_outline_rounded,
                                  color: isCompleted
                                      ? AppColors.success
                                      : isCurrent
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  lesson['title'] ?? '',
                                  style: TextStyle(
                                    color: isLocked
                                        ? AppColors.textSecondary
                                        : AppColors.textPrimary,
                                    fontWeight: isCurrent
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              Text(
                                lesson['duration'] ?? '',
                                style: TextStyle(
                                  color: isCurrent
                                      ? AppColors.primaryLight
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),

                    // كارت ملاحظاتي
                    const Text(
                      'ملاحظاتي',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GlassCard(
                      padding: const EdgeInsets.all(12),
                      borderRadius: 16,
                      child: Column(
                        children: [
                          TextField(
                            controller: _notesController,
                            maxLines: 3,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13.5,
                            ),
                            decoration: const InputDecoration(
                              hintText:
                                  'اكتب ملاحظاتك المهمة حول هذا الدرس هنا...',
                              hintStyle: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton.icon(
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                _showSnackMessage('تم حفظ ملاحظتك بنجاح');
                              },
                              icon: const Icon(Icons.save_outlined, size: 18),
                              label: const Text('حفظ الملاحظة'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primaryLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // زرار الدرس التالي
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 16),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.8),
                border: const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: GradientButton(
                  onPressed: _goToNextLesson,
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        (currentLessonIndex >= sectionLessons.length - 1)
                            ? Icons.workspace_premium_rounded
                            : Icons.skip_next_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        (currentLessonIndex >= sectionLessons.length - 1)
                            ? (isArabic
                                  ? 'إنهاء الكورس والحصول على الشهادة'
                                  : 'Finish Course & Get Certificate')
                            : (isArabic
                                  ? 'إكمال الدرس والانتقال للتالي'
                                  : 'Complete & Next Lesson'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        borderRadius: 14,
        color: isActive ? AppColors.primary.withValues(alpha: 0.16) : null,
        borderColor: isActive ? AppColors.primary : null,
        onTap: onTap,
        child: Column(
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.primaryLight : AppColors.textPrimary,
              size: 21,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive
                    ? AppColors.primaryLight
                    : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
