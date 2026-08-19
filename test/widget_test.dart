// Smoke test: verifies the app boots through its real routing/DI setup
// and lands on the sign-in screen. Replace/extend this as real features
// are added — this only proves the app doesn't crash on startup.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_template/main.dart';
import 'package:flutter_template/core/di/di_exports.dart';
import 'package:flutter_template/core/theme/theme_exports.dart';
import 'package:flutter_template/core/widgets/widgets_exports.dart';
import 'package:flutter_template/features/signin/signin_exports.dart';

void main() {
  setUp(() async {
    await sl.reset();
    await setupLocator();
  });

  testWidgets('App boots and shows the sign-in form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(SigninPage), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byType(CustomTextFormField), findsNWidgets(2));
  });

  testWidgets('Theme toggle switches the app between light and dark', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final themeController = sl<ThemeController>();
    expect(themeController.themeMode, ThemeMode.system);

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();

    expect(themeController.isDarkMode, isTrue);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('Sign-in fields do not force word capitalization', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final fields = tester.widgetList<CustomTextFormField>(
      find.byType(CustomTextFormField),
    );
    expect(fields, isNotEmpty);
    for (final field in fields) {
      expect(field.textCapitalization, TextCapitalization.none);
    }
  });
}
