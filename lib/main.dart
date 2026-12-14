import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player_win/video_player_win.dart';
import 'core/app_notifier.dart';
import 'core/app_pages.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/gradient_background.dart';
import 'features/auth/services/auth_service.dart';
import 'features/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && Platform.isWindows) {
    WindowsVideoPlayer.registerWith();
  }

  // Initialize Supabase concurrently so the animated splash displays at once.
  AuthService.ensureInitialized(
    url: 'https://wgnxliayvyaxiwvlasnn.supabase.co',
    publishableKey: 'sb_publishable_a8e6uTO5sK0CIjf6Jbm_kg_MTtEoH8R',
  );

  runApp(const EduFlowApp());
}

//amrreda26@gmail.com
class EduFlowApp extends StatelessWidget {
  const EduFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'EduFlow',
          locale: AppNotifier.instance.locale,
          themeMode: ThemeMode.dark,
          theme: AppTheme.darkTheme,
          darkTheme: AppTheme.darkTheme,
          builder: (context, child) {
            return GradientBackground(
              child: Directionality(
                textDirection: AppNotifier.instance.textDirection,
                child: child ?? const SizedBox(),
              ),
            );
          },
          home: const SplashScreen(),
          routes: AppPages.routes,
        );
      },
    );
  }
}
