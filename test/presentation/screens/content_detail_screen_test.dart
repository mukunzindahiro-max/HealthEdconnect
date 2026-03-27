import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/models/comment_model.dart';
import 'package:healthedconnectapp/presentation/screens/content_detail_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('ContentDetailScreen', () {
    testWidgets('renders article header', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.text('Article'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    });

    testWidgets('renders video header for video post', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testVideoPost),
        overrides: buildOverrides(),
      );
      expect(find.text('Video'), findsOneWidget);
    });

    testWidgets('renders infographic header', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testInfographicPost),
        overrides: buildOverrides(),
      );
      expect(find.text('Infographic'), findsOneWidget);
    });

    testWidgets('renders post title and body', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.text('Test Article'), findsOneWidget);
      expect(find.text('This is a test article body with enough content.'),
          findsOneWidget);
    });

    testWidgets('renders author info', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.text('Dr. Author'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('renders category badge', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.text('Health & Wellness'), findsOneWidget);
    });

    testWidgets('renders like and bookmark buttons', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
    });

    testWidgets('renders empty comments section', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(comments: []),
      );
      expect(find.text('Comments'), findsOneWidget);
      expect(find.text('No comments yet. Be the first!'), findsOneWidget);
    });

    testWidgets('renders comment input', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.text('Write a comment...'), findsOneWidget);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    });

    testWidgets('renders comments list', (tester) async {
      final comment = CommentModel(
        id: 'c1',
        authorId: 'user-1',
        authorName: 'Alice',
        text: 'Great article!',
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      );

      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(comments: [comment]),
      );
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Great article!'), findsOneWidget);
    });

    testWidgets('renders likes count', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.text('5'), findsWidgets);
    });

    testWidgets('shows delete icon for own comment', (tester) async {
      final mockUser = MockFirebaseUser();
      when(() => mockUser.uid).thenReturn('user-1');

      final comment = CommentModel(
        id: 'c1',
        authorId: 'user-1',
        authorName: 'Me',
        text: 'My comment',
        createdAt: DateTime.now(),
      );

      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(
          comments: [comment],
          firebaseUser: mockUser,
        ),
      );

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('hides delete icon for other user comment', (tester) async {
      final mockUser = MockFirebaseUser();
      when(() => mockUser.uid).thenReturn('different-user');

      final comment = CommentModel(
        id: 'c1',
        authorId: 'user-1',
        authorName: 'Alice',
        text: 'Her comment',
        createdAt: DateTime.now(),
      );

      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(
          comments: [comment],
          firebaseUser: mockUser,
        ),
      );

      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('renders chat bubble icon for comment count', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    });

    testWidgets('renders author avatar placeholder', (tester) async {
      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(),
      );
      expect(find.byIcon(Icons.person), findsWidgets);
    });

    testWidgets('comment author profile image placeholder', (tester) async {
      final comment = CommentModel(
        id: 'c1',
        authorId: 'user-1',
        authorName: 'Alice',
        text: 'Hello!',
        createdAt: DateTime.now(),
      );

      await tester.pumpScreen(
        ContentDetailScreen(post: testPost),
        overrides: buildOverrides(comments: [comment]),
      );

      expect(find.byIcon(Icons.person), findsWidgets);
    });
  });
}
