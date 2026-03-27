import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/help_faq_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('HelpCenterScreen', () {
    testWidgets('renders header', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      expect(find.text('Help Center'), findsOneWidget);
      expect(find.text('How Can We Help You?'), findsOneWidget);
    });

    testWidgets('renders search field', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      expect(find.text('Search...'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('renders FAQ and Contact Us tabs', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      expect(find.text('FAQ'), findsOneWidget);
      expect(find.text('Contact Us'), findsOneWidget);
    });

    testWidgets('renders FAQ categories', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      expect(find.text('Popular Topic'), findsOneWidget);
      expect(find.text('General'), findsOneWidget);
      expect(find.text('Services'), findsOneWidget);
    });

    testWidgets('renders FAQ items', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      expect(find.text('What is HealthEd Connect?'), findsOneWidget);
      expect(find.text('How do I find health articles?'), findsOneWidget);
    });

    testWidgets('first FAQ item is expanded by default', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      expect(
        find.textContaining('HealthEd Connect is a platform'),
        findsOneWidget,
      );
    });

    testWidgets('switches to Contact Us tab', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      await tester.tap(find.text('Contact Us'));
      await tester.pump();

      expect(find.text('Customer Service'), findsOneWidget);
      expect(find.text('Website'), findsOneWidget);
      expect(find.text('Whatsapp'), findsOneWidget);
      expect(find.text('Facebook'), findsOneWidget);
      expect(find.text('Instagram'), findsOneWidget);
    });

    testWidgets('back button is present', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('search filters FAQ items', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      await tester.enterText(find.byType(TextField), 'bookmark');
      await tester.pump();

      expect(find.text('Can I save articles for later?'), findsOneWidget);
      expect(find.text('What is HealthEd Connect?'), findsNothing);
    });

    testWidgets('switching FAQ categories works', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      await tester.tap(find.text('General'));
      await tester.pump();

      expect(find.text('How do I create an account?'), findsOneWidget);
    });

    testWidgets('tapping FAQ tile expands it', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      await tester.tap(find.text('How do I find health articles?'));
      await tester.pump();

      expect(
        find.textContaining('You can browse health articles'),
        findsOneWidget,
      );
    });

    testWidgets('contact us search filters items', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      await tester.tap(find.text('Contact Us'));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'facebook');
      await tester.pump();

      expect(find.text('Facebook'), findsOneWidget);
      expect(find.text('Instagram'), findsNothing);
    });

    testWidgets('contact tile expands on tap', (tester) async {
      await tester.pumpScreen(const HelpCenterScreen());

      await tester.tap(find.text('Contact Us'));
      await tester.pump();

      await tester.tap(find.text('Customer Service'));
      await tester.pump();

      expect(find.textContaining('jmukunzindahiro@gmail.com'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
    });
  });
}
