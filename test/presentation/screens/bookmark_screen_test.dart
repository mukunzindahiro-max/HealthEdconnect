import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/bookmark_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('BookmarkScreen', () {
    testWidgets('renders header and tabs', (tester) async {
      await tester.pumpScreen(
        const Scaffold(body: BookmarkScreen()),
        overrides: buildOverrides(),
      );

      expect(find.text('HealthConnect'), findsOneWidget);
      expect(find.text('Article'), findsOneWidget);
      expect(find.text('Video'), findsOneWidget);
      expect(find.text('Infographics'), findsOneWidget);
    });

    testWidgets('shows empty state when no bookmarks', (tester) async {
      await tester.pumpScreen(
        const Scaffold(body: BookmarkScreen()),
        overrides: buildOverrides(posts: [testPost], bookmarkIds: {}),
      );

      expect(find.text('No bookmarks yet'), findsOneWidget);
    });

    testWidgets('shows bookmarked posts', (tester) async {
      await tester.pumpScreen(
        const Scaffold(body: BookmarkScreen()),
        overrides: buildOverrides(
          posts: [testPost],
          bookmarkIds: {'post-1'},
        ),
      );

      expect(find.text('Test Article'), findsOneWidget);
    });

    testWidgets('has TabBar with 3 tabs', (tester) async {
      await tester.pumpScreen(
        const Scaffold(body: BookmarkScreen()),
        overrides: buildOverrides(),
      );

      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byType(Tab), findsNWidgets(3));
    });
  });
}
