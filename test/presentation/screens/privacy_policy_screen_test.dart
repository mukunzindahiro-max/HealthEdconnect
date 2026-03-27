import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/privacy_policy_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('PrivacyPolicyScreen', () {
    testWidgets('renders header and back button', (tester) async {
      await tester.pumpScreen(const PrivacyPolicyScreen());

      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    });

    testWidgets('renders last update date', (tester) async {
      await tester.pumpScreen(const PrivacyPolicyScreen());

      expect(find.text('Last Update: 25/03/2026'), findsOneWidget);
    });

    testWidgets('renders all section headings', (tester) async {
      await tester.pumpScreen(const PrivacyPolicyScreen());

      expect(find.text('Information We Collect'), findsOneWidget);
      expect(find.text('How We Use Your Information'), findsOneWidget);
      expect(find.text('Data Storage & Security'), findsOneWidget);
      expect(find.text('Third-Party Services'), findsOneWidget);
      expect(find.text('Your Rights'), findsOneWidget);
      expect(find.text('Terms & Conditions'), findsOneWidget);
      expect(find.text('Contact Us'), findsOneWidget);
    });

    testWidgets('renders intro paragraph', (tester) async {
      await tester.pumpScreen(const PrivacyPolicyScreen());

      expect(
        find.textContaining('HealthEdConnect'),
        findsWidgets,
      );
    });
  });
}
