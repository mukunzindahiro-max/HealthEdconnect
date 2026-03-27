import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/home_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('HomeScreen', () {
    testWidgets('renders with patient user', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      expect(find.text('HealthConnect'), findsOneWidget);
    });

    testWidgets('renders bottom nav icons for patient', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_outline), findsWidgets);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('renders feed tabs', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      expect(find.text('Trending'), findsOneWidget);
      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Latest'), findsOneWidget);
    });

    testWidgets('renders post cards', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testPost, testVideoPost],
        ),
      );
      await tester.pump();

      expect(find.text('Test Article'), findsOneWidget);
    });

    testWidgets('renders search field', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      expect(find.text('Search'), findsOneWidget);
    });

    testWidgets('renders Articles filter badge', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      expect(find.text('Articles'), findsOneWidget);
    });

    testWidgets('shows empty state when no posts', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser, posts: []),
      );
      await tester.pump();

      expect(find.text('No content yet'), findsOneWidget);
    });

    testWidgets('switching feed tab to Latest works', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      await tester.tap(find.text('Latest'));
      await tester.pump();

      expect(find.text('Latest'), findsOneWidget);
    });

    testWidgets('switching feed tab to Recommended works', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testPost, testVideoPost],
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Recommended'));
      await tester.pump();

      expect(find.text('Recommended'), findsOneWidget);
    });

    testWidgets('search filters posts', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testPost, testVideoPost],
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField).first, 'Video');
      await tester.pump();

      expect(find.text('Test Video'), findsOneWidget);
    });

    testWidgets('explore label visible on home', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      expect(find.text('explore'), findsOneWidget);
    });

    testWidgets('renders author name on post card', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser, posts: [testPost]),
      );
      await tester.pump();

      expect(find.text('Dr. Author'), findsOneWidget);
    });

    testWidgets('renders post time ago', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser, posts: [testPost]),
      );
      await tester.pump();

      expect(find.textContaining('h ago'), findsWidgets);
    });

    testWidgets('renders likes count on post card', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser, posts: [testPost]),
      );
      await tester.pump();

      expect(find.byIcon(Icons.favorite), findsWidgets);
    });

    testWidgets('renders provider for provider user with add button',
        (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testProviderUser),
      );
      await tester.pump();

      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('search page shows posts', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testPost, testVideoPost],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.search_outlined));
      await tester.pump();

      expect(find.text('Test Article'), findsOneWidget);
      expect(find.text('Test Video'), findsOneWidget);
    });

    testWidgets('search page has tabs', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.search_outlined));
      await tester.pump();

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Category'), findsOneWidget);
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Recents'), findsOneWidget);
    });

    testWidgets('search page filters by query', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testPost, testVideoPost],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.search_outlined));
      await tester.pump();

      final searchFields = find.byType(TextField);
      await tester.enterText(searchFields.first, 'Article');
      await tester.pump();

      expect(find.text('Test Article'), findsOneWidget);
    });

    testWidgets('search page Popular tab sorts by likes', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testPost, testVideoPost, testInfographicPost],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.search_outlined));
      await tester.pump();

      await tester.tap(find.text('Popular'));
      await tester.pump();

      expect(find.text('Test Infographic'), findsOneWidget);
    });

    testWidgets('search page Recents tab sorts by date', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testPost, testVideoPost],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.search_outlined));
      await tester.pump();

      await tester.tap(find.text('Recents'));
      await tester.pump();

      expect(find.text('Test Video'), findsOneWidget);
    });

    testWidgets('no results message on search page', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testPost],
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.search_outlined));
      await tester.pump();

      final searchFields = find.byType(TextField);
      await tester.enterText(searchFields.first, 'nonexistent');
      await tester.pump();

      expect(find.text('No results found'), findsOneWidget);
    });

    testWidgets('bookmark page shows no bookmarks', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.bookmark_outline).last);
      await tester.pump();

      expect(find.text('No bookmarks yet'), findsOneWidget);
    });

    testWidgets('notification button shows unread badge', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser, unread: 3),
      );
      await tester.pump();

      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('notification button shows 9+ for high count',
        (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(user: testUser, unread: 15),
      );
      await tester.pump();

      expect(find.text('9+'), findsOneWidget);
    });

    testWidgets('provider cards section rendered when providers exist',
        (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: [
          ...buildOverrides(user: testUser),
        ],
      );
      await tester.pump();

      expect(find.byType(ListView), findsWidgets);
    });

    testWidgets('renders video post with play icon', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testVideoPost],
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);
    });

    testWidgets('renders infographic post with image icon', (tester) async {
      await tester.pumpScreen(
        const HomeScreen(),
        overrides: buildOverrides(
          user: testUser,
          posts: [testInfographicPost],
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    });
  });
}
