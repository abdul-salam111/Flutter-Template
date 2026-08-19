// Smoke test: verifies the app boots through its real routing/DI setup
// and lands on the sign-in screen. Replace/extend this as real features
// are added — this only proves the app doesn't crash on startup.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_template/main.dart';
import 'package:flutter_template/core/di/di_exports.dart';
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
}
