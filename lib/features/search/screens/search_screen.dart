import 'package:flutter/material.dart';
import '../../../core/app_notifier.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../models/course_model.dart';
import '../../courses/screens/courses_screen.dart';
import '../../courses/services/course_service.dart';
import '../../courses/widgets/course_card.dart';
import '../../courses/widgets/search_field.dart';
import '../widgets/skill_grid.dart';

final List<String> _recentSearchesStore = [];

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<CourseModel> _popularCourses = [];

  @override
  void initState() {
    super.initState();
    _loadPopular();
  }

  Future<void> _loadPopular() async {
    final list = await CourseService.fetchCourses();
    if (!mounted) return;
    setState(() {
      _popularCourses = list.take(3).toList();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String term) {
    final q = term.trim();
    if (q.isEmpty) return;
    setState(() {
      _recentSearchesStore.remove(q);
      _recentSearchesStore.insert(0, q);
    });
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CoursesScreen(initialQuery: q)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: AppNotifier.instance.textDirection,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Back + search
              Row(
                children: [
                  AnimatedTapIcon(
                    icon: Icons.arrow_back_rounded,
                    size: 22,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: AppSearchField(
                      controller: _controller,
                      hint: 'Search for a course, skill or topic...',
                      autofocus: true,
                      onSubmitted: _search,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Recent searches (only shown when the user has searched for something)
              if (_recentSearchesStore.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent searches',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(_recentSearchesStore.clear),
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          color: AppColors.primaryLight,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final term in _recentSearchesStore)
                      InputChip(
                        label: Text(term),
                        labelStyle: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                        backgroundColor: AppColors.surface.withValues(
                          alpha: 0.8,
                        ),
                        side: const BorderSide(color: AppColors.border),
                        deleteIconColor: AppColors.textSecondary,
                        onPressed: () => _search(term),
                        onDeleted: () =>
                            setState(() => _recentSearchesStore.remove(term)),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              // Most searched
              if (_popularCourses.isNotEmpty) ...[
                const Text(
                  'Most searched',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                for (final course in _popularCourses) ...[
                  CourseCard(course: course),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 12),
              ],

              // Browse by skill
              const Text(
                'Browse by skill',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              SkillGrid(onSelect: _search),
            ],
          ),
        ),
      ),
    );
  }
}