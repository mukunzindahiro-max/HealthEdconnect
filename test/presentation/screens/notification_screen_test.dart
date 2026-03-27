import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/presentation/screens/notification_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('NotificationScreen', () {
    testWidgets('renders header', (tester) async {
      await tester.pumpScreen(
        const NotificationScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    });

    testWidgets('renders empty state', (tester) async {
      await tester.pumpScreen(
        const NotificationScreen(),
        overrides: buildOverrides(notifications: []),
      );

      expect(find.text('No notifications yet'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    });

    testWidgets('renders notification tiles with messages', (tester) async {
      await tester.pumpScreen(
        const NotificationScreen(),
        overrides: buildOverrides(
          notifications: [testNotification, testLikeNotification],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Test Post'), findsNWidgets(2));
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('shows mark all button when unread exist', (tester) async {
      await tester.pumpScreen(
        const NotificationScreen(),
        overrides: buildOverrides(
          notifications: [testNotification],
          unread: 2,
        ),
      );

      expect(find.text('Mark all'), findsOneWidget);
    });

    testWidgets('hides mark all when no unread', (tester) async {
      await tester.pumpScreen(
        const NotificationScreen(),
        overrides: buildOverrides(
          notifications: [testNotification],
          unread: 0,
        ),
      );

      expect(find.text('Mark all'), findsNothing);
    });

    testWidgets('shows comment type icon', (tester) async {
      await tester.pumpScreen(
        const NotificationScreen(),
        overrides: buildOverrides(
          notifications: [testNotification],
        ),
      );

      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    });

    testWidgets('shows like type icon', (tester) async {
      await tester.pumpScreen(
        const NotificationScreen(),
        overrides: buildOverrides(
          notifications: [testLikeNotification],
        ),
      );

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('shows post title in notification', (tester) async {
      await tester.pumpScreen(
        const NotificationScreen(),
        overrides: buildOverrides(
          notifications: [testNotification],
        ),
      );

      expect(find.text('Test Post'), findsOneWidget);
    });
  });
}
