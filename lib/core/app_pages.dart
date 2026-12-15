import 'package:flutter/material.dart';
import '../features/auth/screens/login_in.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/certificates/screens/certificates_screen.dart';
import '../features/courses/screens/course_details_screen.dart';
import '../features/courses/screens/courses_screen.dart';
import '../features/courses/screens/lesson_player_screen.dart';
import '../features/navigation/screens/main_navigation.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/progress/screens/progress_screen.dart';
import '../features/quiz/screens/quizzes_list_screen.dart';
import '../features/quiz/screens/result_screen.dart';
import '../features/search/screens/search_screen.dart';
import '../features/profile/screens/favorites_screen.dart';
import '../features/profile/screens/my_courses_screen.dart';
import '../features/profile/screens/my_quizzes_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/live/screens/live_session_screen.dart';
import 'app_routes.dart';

class AppPages {
  static Map<String, WidgetBuilder> routes = {
    AppRoutes.login: (context) => const LoginInScreen(),
    AppRoutes.register: (context) => const RegisterScreen(),
    AppRoutes.home: (context) => const MainNavigation(),
    AppRoutes.search: (context) => const SearchScreen(),
    AppRoutes.courses: (context) => const CoursesScreen(),
    AppRoutes.courseDetails: (context) => const CourseDetailsScreen(),
    AppRoutes.lessonPlayer: (context) => const LessonPlayerScreen(),
    AppRoutes.progress: (context) => const ProgressScreen(),
    AppRoutes.quizzes: (context) => const QuizzesListScreen(),
    AppRoutes.quizResult: (context) => const ResultScreen(score: 3, total: 4),
    AppRoutes.notifications: (context) => const NotificationsScreen(),
    AppRoutes.certificates: (context) => const CertificatesScreen(),
    AppRoutes.myCourses: (context) => const MyCoursesScreen(),
    AppRoutes.favorites: (context) => const FavoritesScreen(),
    AppRoutes.myQuizzes: (context) => const MyQuizzesScreen(),
    AppRoutes.profile: (context) => const ProfileScreen(),
    AppRoutes.settings: (context) => const SettingsScreen(),
    AppRoutes.liveSession: (context) => const LiveSessionScreen(),
  };
}
