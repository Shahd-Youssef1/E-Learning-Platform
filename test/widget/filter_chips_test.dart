import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/features/courses/widgets/filter_chips.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows every filter label', (tester) async {
    await tester.pumpWidget(_wrap(
      FilterChips(
        filters: const ['All', 'Programming', 'Design'],
        selected: 'All',
        onSelected: (_) {},
      ),
    ));

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Programming'), findsOneWidget);
    expect(find.text('Design'), findsOneWidget);
  });

  testWidgets('tapping a chip calls onSelected with its label', (tester) async {
    String? picked;

    await tester.pumpWidget(_wrap(
      FilterChips(
        filters: const ['All', 'Programming', 'Design'],
        selected: 'All',
        onSelected: (value) => picked = value,
      ),
    ));

    await tester.tap(find.text('Design'));
    await tester.pump();

    expect(picked, 'Design');
  });
}