import 'package:flutter/material.dart';

import '../../../core/app_notifier.dart';
import '../../courses/screens/courses_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../progress/screens/progress_screen.dart';
import '../../quiz/screens/quizzes_list_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../widgets/bottom_nav_bar.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;

  const MainNavigation({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  final List<Widget> screens = const [
    HomeScreen(),
    CoursesScreen(),
    ProgressScreen(),
    QuizzesListScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            body: IndexedStack(index: currentIndex, children: screens),
            bottomNavigationBar: BottomNavBar(
              currentIndex: currentIndex,
              onTap: (index) {
                setState(() {
                  currentIndex = index;
                });
              },
            ),
          ),
        );
      },
    );
  }
}
