import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Siguraduhing tama ang import path na ito papunta sa iyong splash_screen.dart
import 'package:livein/screens/shared/splash_screen.dart';

void main() {
  testWidgets('SplashScreen shows "Tap anywhere" and a logo', (
    WidgetTester tester,
  ) async {
    // Pinalitan natin ang LandingPage ng SplashScreen para tugma sa main.dart mo
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    // Allow animations/frames to settle.
    await tester.pumpAndSettle();

    // Verify the "Tap anywhere" text is present.
    expect(find.text('Tap anywhere'), findsOneWidget);

    // Verify that either an Image (asset) or a FlutterLogo fallback is present.
    final imageFound = tester.widgetList(find.byType(Image)).isNotEmpty;
    final flutterLogoFound =
        tester.widgetList(find.byType(FlutterLogo)).isNotEmpty;

    expect(
      imageFound || flutterLogoFound,
      isTrue,
      reason: 'Expected to find an Image or FlutterLogo on the SplashScreen',
    );
  });
}
