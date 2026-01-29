// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import '../lib/main.dart';
import '../lib/screens/splash_screen.dart';

void main() {
  testWidgets('App starts with SplashScreen and navigates', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that SplashScreen is shown.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Postpartum Care Companion'), findsOneWidget);

    // Wait for the splash screen animation and navigation to complete.
    await tester.pumpAndSettle(const Duration(seconds: 4)); // Wait longer than the 3s splash

    // Verify that we have navigated away from the splash screen.
    expect(find.byType(SplashScreen), findsNothing);

  });
}
