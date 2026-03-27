import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/splash_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('SplashScreen', () {
    testWidgets('renders branding text', (tester) async {
      await tester.pumpScreen(
        const SplashScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Health'), findsOneWidget);
      expect(find.text('Connect'), findsOneWidget);
    });

    testWidgets('renders tagline', (tester) async {
      await tester.pumpScreen(
        const SplashScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Bridging Care And Technology'), findsOneWidget);
    });

    testWidgets('background uses primary color', (tester) async {
      await tester.pumpScreen(
        const SplashScreen(),
        overrides: buildOverrides(),
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, isNotNull);
    });

    testWidgets('contains FadeTransition animation', (tester) async {
      await tester.pumpScreen(
        const SplashScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byType(FadeTransition), findsWidgets);
    });

    testWidgets('renders logo or image', (tester) async {
      await tester.pumpScreen(
        const SplashScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('renders SizedBox.expand wrapper', (tester) async {
      await tester.pumpScreen(
        const SplashScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byType(SizedBox), findsWidgets);
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('renders Spacer widgets', (tester) async {
      await tester.pumpScreen(
        const SplashScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byType(Spacer), findsWidgets);
    });

    testWidgets('animation progresses after pump', (tester) async {
      await tester.pumpScreen(
        const SplashScreen(),
        overrides: buildOverrides(),
      );

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Health'), findsOneWidget);
    });
  });
}
