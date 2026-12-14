import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/staggered_entrance.dart';
import '../../../models/course_model.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../services/course_service.dart';
import '../widgets/course_card.dart';
import '../widgets/filter_chips.dart';
import '../widgets/search_field.dart';

class CoursesScreen extends StatefulWidget {
  final String initialCategory;
  final String initialQuery;

  const CoursesScreen({
    super.key,
    this.initialCategory = 'All',
    this.initialQuery = '',
  });

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  static const _filters = ['All', 'Programming', 'Design', 'Marketing', 'Data'];

  List<CourseModel> _all = [];
  bool _isLoading = true;
  int _lastTick = -1;

  late final TextEditingController _controller;
  late String _category;
  late String _query;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _query = widget.initialQuery;
    _controller = TextEditingController(text: widget.initialQuery);
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final courses = await CourseService.fetchCourses();
    if (!mounted) return;
    setState(() {
      _all = courses;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<CourseModel> get _filtered {
    final q = _query.trim().toLowerCase();
    return _all.where((c) {
      final matchCategory =
          _category == 'All' ||
          c.category.toLowerCase() == _category.toLowerCase();
      final matchQuery = c.title.toLowerCase().contains(q);
      return matchCategory && matchQuery;
    }).toList();
  }

  String _filterLabel(String filter, bool isArabic) {
    if (!isArabic) return filter;
    switch (filter) {
      case 'All':
        return 'الكل';
      case 'Programming':
        return 'برمجة';
      case 'Design':
        return 'تصميم';
      case 'Marketing':
        return 'تسويق';
      case 'Data':
        return 'بيانات';
      default:
        return filter;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        if (_lastTick != AppNotifier.instance.progressUpdateTick) {
          _lastTick = AppNotifier.instance.progressUpdateTick;
          _loadCourses();
        }
        final isArabic = AppNotifier.instance.isArabic;
        final courses = _filtered;

        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 12),
                    child: Row(
                      children: [
                        if (Navigator.of(context).canPop()) ...[
                          AnimatedTapIcon(
                            icon: Icons.arrow_back_rounded,
                            size: 22,
                            tooltip: isArabic ? 'رجوع' : 'Back',
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          AppStrings.allCourses,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AppSearchField(
                      hint: AppStrings.searchCoursesHint,
                      controller: _controller,
                      onChanged: (val) {
                        setState(() {
                          _query = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  FilterChips(
                    filters: _filters
                        .map((f) => _filterLabel(f, isArabic))
                        .toList(),
                    selected: _filterLabel(_category, isArabic),
                    onSelected: (label) {
                      final originalIndex = _filters
                          .map((f) => _filterLabel(f, isArabic))
                          .toList()
                          .indexOf(label);
                      setState(() {
                        _category = originalIndex >= 0
                            ? _filters[originalIndex]
                            : label;
                      });
                    },
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryMedium,
                            ),
                          )
                        : courses.isEmpty
                            ? Center(
                                child: Text(
                                  AppStrings.noCoursesAvailable,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                  16,
                                  8,
                                  16,
                                  BottomNavBar.scrollBottomPadding(context),
                                ),
                                itemCount: courses.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 10),
                                itemBuilder: (context, i) => StaggeredEntrance(
                                  index: i,
                                  child: CourseCard(course: courses[i]),
                                ),
                              ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
