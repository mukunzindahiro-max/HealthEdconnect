import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/provider_home_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('ProviderHomeScreen', () {
    testWidgets('renders dashboard with provider user', (tester) async {
      await tester.pumpScreen(
        const ProviderHomeScreen(),
        overrides: buildOverrides(user: testProviderUser),
      );
      await tester.pump();

      expect(find.textContaining('Hello, Dr.'), findsOneWidget);
    });

    testWidgets('renders bottom nav with 4 items', (tester) async {
      await tester.pumpScreen(
        const ProviderHomeScreen(),
        overrides: buildOverrides(user: testProviderUser),
      );
      await tester.pump();

      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Patients'), findsOneWidget);
      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('renders stat cards', (tester) async {
      await tester.pumpScreen(
        const ProviderHomeScreen(),
        overrides: buildOverrides(user: testProviderUser),
      );
      await tester.pump();

      expect(find.text('My Patients'), findsOneWidget);
      expect(find.text('Appointments Today'), findsOneWidget);
      expect(find.text('Published Articles'), findsOneWidget);
    });

    testWidgets('navigates to patients tab', (tester) async {
      await tester.pumpScreen(
        const ProviderHomeScreen(),
        overrides: buildOverrides(user: testProviderUser),
      );
      await tester.pump();

      await tester.tap(find.text('Patients'));
      await tester.pump();

      expect(find.text('No patients yet'), findsOneWidget);
    });

    testWidgets('navigates to schedule tab', (tester) async {
      await tester.pumpScreen(
        const ProviderHomeScreen(),
        overrides: buildOverrides(user: testProviderUser),
      );
      await tester.pump();

      await tester.tap(find.text('Schedule'));
      await tester.pump();

      expect(find.text('No appointments scheduled'), findsOneWidget);
    });

    testWidgets('renders notification button', (tester) async {
      await tester.pumpScreen(
        const ProviderHomeScreen(),
        overrides: buildOverrides(user: testProviderUser),
      );
      await tester.pump();

      expect(find.byIcon(Icons.notifications_none_rounded), findsWidgets);
    });

    testWidgets('shows specialization on dashboard', (tester) async {
      await tester.pumpScreen(
        const ProviderHomeScreen(),
        overrides: buildOverrides(user: testProviderUser),
      );
      await tester.pump();

      expect(find.text('Cardiology'), findsOneWidget);
    });
  });
}
