import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/core/app_notifier.dart';

void main() {
  final notifier = AppNotifier.instance;

  tearDown(() {
    notifier.setDarkMode(true);
    notifier.setLanguage('العربية');
  });

  test('default state is dark theme and Arabic (RTL)', () {
    expect(notifier.isDark, isTrue);
    expect(notifier.isArabic, isTrue);
    expect(notifier.textDirection, TextDirection.rtl);
    expect(notifier.locale, const Locale('ar'));
  });

  test('switching to English changes direction and locale', () {
    notifier.setLanguage('English');

    expect(notifier.isArabic, isFalse);
    expect(notifier.textDirection, TextDirection.ltr);
    expect(notifier.locale, const Locale('en'));
  });

  test('toggleTheme flips dark mode', () {
    notifier.toggleTheme();
    expect(notifier.isDark, isFalse);

    notifier.toggleTheme();
    expect(notifier.isDark, isTrue);
  });

  test('listeners are notified when the value really changes', () {
    var calls = 0;
    void listener() => calls++;
    notifier.addListener(listener);

    notifier.setLanguage('English');
    expect(calls, 1);

    notifier.removeListener(listener);
  });

  test('listeners are NOT notified when the value is the same', () {
    var calls = 0;
    void listener() => calls++;
    notifier.addListener(listener);

    notifier.setLanguage('العربية'); // نفس اللغة الحالية
    notifier.setDarkMode(true); // نفس الوضع الحالي

    expect(calls, 0);
    notifier.removeListener(listener);
  });

  test('notifyProgressChanged increases the tick and notifies', () {
    var calls = 0;
    void listener() => calls++;
    notifier.addListener(listener);
    final before = notifier.progressUpdateTick;

    notifier.notifyProgressChanged();

    expect(notifier.progressUpdateTick, before + 1);
    expect(calls, 1);
    notifier.removeListener(listener);
  });
}