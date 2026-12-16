import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/features/courses/widgets/search_field.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows the hint text', (tester) async {
    await tester.pumpWidget(_wrap(const AppSearchField(hint: 'Search here')));

    expect(find.text('Search here'), findsOneWidget);
  });

  testWidgets('typing calls onChanged with the typed text', (tester) async {
    String typed = '';

    await tester.pumpWidget(_wrap(
      AppSearchField(onChanged: (value) => typed = value),
    ));

    await tester.enterText(find.byType(TextField), 'flutter');

    expect(typed, 'flutter');
  });

  testWidgets('submitting calls onSubmitted', (tester) async {
    String submitted = '';

    await tester.pumpWidget(_wrap(
      AppSearchField(onSubmitted: (value) => submitted = value),
    ));

    await tester.enterText(find.byType(TextField), 'python');
    await tester.testTextInput.receiveAction(TextInputAction.search);

    expect(submitted, 'python');
  });

  testWidgets('readOnly field still reacts to tap (used on Home)', (tester) async {
    var tapped = false;

    await tester.pumpWidget(_wrap(
      AppSearchField(readOnly: true, onTap: () => tapped = true),
    ));

    await tester.tap(find.byType(TextField));

    expect(tapped, isTrue);
  });
}