import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/content_creation_screen.dart';
import '../../helpers/pump_app.dart';

Widget buildScreen() => const Scaffold(
      body: ContentCreationScreen(
        authorId: 'author-1',
        authorName: 'Dr. Test',
      ),
    );

void main() {
  group('ContentCreationScreen', () {
    testWidgets('renders HealthConnect header', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('HealthConnect'), findsOneWidget);
    });

    testWidgets('renders tabs', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Article'), findsWidgets);
      expect(find.text('Video'), findsWidgets);
      expect(find.text('Infographics'), findsWidgets);
    });

    testWidgets('renders article form create title', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Create Health Article'), findsOneWidget);
    });

    testWidgets('renders title and content hints', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Title . . .'), findsOneWidget);
      expect(find.text('Write your content here . . .'), findsOneWidget);
    });

    testWidgets('renders article description', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(
        find.textContaining('Share valuable health knowledge'),
        findsOneWidget,
      );
    });

    testWidgets('renders category dropdown', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Select Category . . .'), findsOneWidget);
    });

    testWidgets('renders submit button', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Submit for review'), findsOneWidget);
    });

    testWidgets('submit shows validation error when fields are empty',
        (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      await tester.ensureVisible(find.text('Submit for review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit for review'));
      await tester.pump();

      expect(find.text('Please fill in all fields'), findsOneWidget);
    });

    testWidgets('renders article outlined icon', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.article_outlined), findsOneWidget);
    });

    testWidgets('switch to Video tab', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      await tester.tap(find.text('Video').last);
      await tester.pumpAndSettle();

      expect(find.text('Create Health Video'), findsOneWidget);
      expect(find.byIcon(Icons.videocam_outlined), findsWidgets);
    });

    testWidgets('switch to Infographics tab', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      await tester.tap(find.text('Infographics').last);
      await tester.pumpAndSettle();

      expect(find.text('Create Health Infographic'), findsOneWidget);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    });

    testWidgets('fill in title field', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      final titleField = find.byType(TextField).first;
      await tester.enterText(titleField, 'My Article Title');
      await tester.pump();

      expect(find.text('My Article Title'), findsOneWidget);
    });

    testWidgets('renders check circle icon on submit button', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('renders attach image button', (tester) async {
      await tester.pumpScreen(
        buildScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Attach Image'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
    });
  });
}
