import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:e_learning_platform/core/app_strings.dart';
import 'package:e_learning_platform/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app starts, passes the splash and reaches login or home',
          (tester) async {
        app.main();
        await tester.pump();

        final loginByText = find.text(AppStrings.signInBtn);
        final homeByText = find.text(AppStrings.navHome);
        final textFields = find.byType(TextField);
        final elevatedButtons = find.byType(ElevatedButton);

        var reached = false;
        for (var i = 0; i < 80 && !reached; i++) {
          await tester.pump(const Duration(milliseconds: 500));
          reached = loginByText.evaluate().isNotEmpty ||
              homeByText.evaluate().isNotEmpty ||
              textFields.evaluate().isNotEmpty ||
              elevatedButtons.evaluate().isNotEmpty;
        }

        debugPrint('Scaffolds count: ${find.byType(Scaffold).evaluate().length}');
        debugPrint('Progress indicators: ${find.byType(CircularProgressIndicator).evaluate().length}');

        expect(
          reached,
          isTrue,
          reason: 'التطبيق ما وصلش لشاشة تسجيل الدخول ولا الرئيسية',
        );
      });
}