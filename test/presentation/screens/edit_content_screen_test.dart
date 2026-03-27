import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/edit_content_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('EditContentScreen', () {
    testWidgets('renders header', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      expect(find.text('Edit Content'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('pre-fills form with post data', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      expect(find.text('Test Article'), findsOneWidget);
      expect(find.text('This is a test article body with enough content.'),
          findsOneWidget);
    });

    testWidgets('renders save button', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      expect(find.text('Save Changes'), findsOneWidget);
    });

    testWidgets('renders image preview area', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      expect(find.text('Tap to add image'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);
    });

    testWidgets('renders category dropdown', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      expect(find.text('Health & Wellness'), findsWidgets);
    });

    testWidgets('shows validation error on empty title', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      final titleField = find.byType(TextField).first;
      await tester.enterText(titleField, '');
      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await tester.pump();

      expect(find.text('Please fill in all fields'), findsOneWidget);
    });

    testWidgets('delete button shows confirmation dialog', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('Delete Content'), findsOneWidget);
      expect(find.text('Are you sure you want to delete this content? This cannot be undone.'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('delete cancel dismisses dialog', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Content'), findsNothing);
    });

    testWidgets('renders check circle icon on save button', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('renders camera icon on image preview', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.camera_alt), findsOneWidget);
    });

    testWidgets('renders image placeholder icon', (tester) async {
      await tester.pumpScreen(
        EditContentScreen(post: testPost),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    });
  });
}
