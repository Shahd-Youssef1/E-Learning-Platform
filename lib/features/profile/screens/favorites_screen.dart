import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../models/course_model.dart';
import '../../courses/screens/course_details_screen.dart';
import '../../courses/services/course_service.dart';
import '../../courses/services/favorites_service.dart';
import '../../navigation/screens/main_navigation.dart';
import '../../progress/widgets/official_brand_icon.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _isLoading = true;
  List<CourseModel> _favoriteCourses = [];

  @override
  void initState() {
    super.initState();
    _loadFavoriteCourses();
  }

  Future<void> _loadFavoriteCourses() async {
    final allCourses = await CourseService.fetchCourses();
    final favoriteIds = await FavoritesService.getFavoriteCourseIds();

    if (!mounted) return;
    setState(() {
      _favoriteCourses = allCourses
          .where((c) => favoriteIds.contains(c.id))
          .toList();
      _isLoading = false;
    });
  }

  Future<void> _removeFromFavorites(CourseModel course, bool isArabic) async {
    await FavoritesService.removeFavorite(course.id);
    if (!mounted) return;
    setState(() {
      _favoriteCourses.removeWhere((c) => c.id == course.id);
    });
    AppSnackBar.show(
      context,
      isArabic
          ? 'تمت إزالة الكورس من المفضلة'
          : 'Course removed from favorites',
      backgroundColor: AppColors.primary,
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
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ),
              title: Text(
                AppStrings.favoritesTitle,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: SafeArea(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryLight,
                      ),
                    )
                  : _favoriteCourses.isEmpty
                  ? _buildEmptyState(isArabic)
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _favoriteCourses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final course = _favoriteCourses[index];
                        return _buildCourseCard(course, isArabic);
                      },
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCourseCard(CourseModel course, bool isArabic) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CourseDetailsScreen(course: course),
          ),
        ).then((_) => _loadFavoriteCourses());
      },
      child: Row(
        children: [
          OfficialBrandIcon(
            title: course.title,
            category: course.category,
            size: 46,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  textAlign: TextAlign.start,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      course.instructor,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const Text(
                      '·',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    Text(
                      '${course.lessons} ${AppStrings.lessons}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const Text(
                      '·',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    Text(
                      '${course.hours} ${AppStrings.hours}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedTapIcon(
            icon: Icons.favorite_rounded,
            size: 20,
            color: Accents.favorites,
            pressedColor: Accents.favorites,
            useSurface: true,
            borderRadius: 12,
            tooltip: isArabic ? 'إزالة من المفضلة' : 'Remove from favorites',
            onTap: () => _removeFromFavorites(course, isArabic),
          ),
          const SizedBox(width: 8),
          GradientButton(
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailsScreen(course: course),
                ),
              ).then((_) => _loadFavoriteCourses());
            },
            child: Text(
              isArabic ? 'دخول' : 'Enter',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Accents.favorites.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Accents.favorites.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Accents.favorites,
                size: 42,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              AppStrings.noFavoritesYet,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic
                  ? 'اضغط على أيقونة القلب داخل أي كورس لحفظه هنا والرجوع إليه بسهولة!'
                  : 'Tap the heart icon inside any course to save it here for quick access!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainNavigation(initialIndex: 1),
                  ),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.explore_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.browseCoursesBtn,
                    style: const TextStyle(
                      color: Colors.white,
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
