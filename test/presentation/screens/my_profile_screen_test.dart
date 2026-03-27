import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/presentation/screens/my_profile_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('MyProfileScreen', () {
    testWidgets('renders patient profile', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John Doe', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('Patient'), findsOneWidget);
    });

    testWidgets('renders provider profile with specialization',
        (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(
          name: 'Dr. Jane',
          role: 'provider',
          specialization: 'Cardiology',
        ),
        overrides: buildOverrides(),
      );

      expect(find.text('Dr. Jane'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('renders Care Provider label when no specialization',
        (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'Dr. Jane', role: 'provider'),
        overrides: buildOverrides(),
      );

      expect(find.text('Care Provider'), findsOneWidget);
    });

    testWidgets('renders all menu items for patient', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Favorite'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Help'), findsOneWidget);
      expect(find.text('Delete Account'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
    });

    testWidgets('renders My Content for provider', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'Dr. Jane', role: 'provider'),
        overrides: buildOverrides(),
      );

      expect(find.text('My Content'), findsOneWidget);
    });

    testWidgets('hides My Content for patient', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.text('My Content'), findsNothing);
    });

    testWidgets('renders default name when null', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('User'), findsOneWidget);
      expect(find.text('Patient'), findsOneWidget);
    });

    testWidgets('renders notification button', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    });

    testWidgets('renders profile edit icon', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.edit), findsOneWidget);
    });

    testWidgets('renders delete account as destructive', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('renders menu arrow icons', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.arrow_forward_ios), findsWidgets);
    });

    testWidgets('logout shows confirmation dialog', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to logout?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('logout cancel dismisses dialog', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to logout?'), findsNothing);
    });

    testWidgets('logout confirmed calls signOut', (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.signOut()).thenAnswer((_) async {});

      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Logout'));
      await tester.pumpAndSettle();

      verify(() => mockAuth.signOut()).called(1);
    });

    testWidgets('delete account shows confirmation dialog', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      await tester.ensureVisible(find.text('Delete Account'));
      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();

      expect(find.text('This will permanently delete your account and all your data. This action cannot be undone.'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('delete account confirmed calls deleteAccount',
        (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.deleteAccount()).thenAnswer((_) async {});

      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.ensureVisible(find.text('Delete Account'));
      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => mockAuth.deleteAccount()).called(1);
    });

    testWidgets('delete account error shows snackbar', (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.deleteAccount())
          .thenThrow(Exception('requires-recent-login'));

      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.ensureVisible(find.text('Delete Account'));
      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(
        find.text(
            'Please log out and log back in before deleting your account.'),
        findsOneWidget,
      );
    });

    testWidgets('delete account generic error shows generic message',
        (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.deleteAccount()).thenThrow(Exception('network'));

      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.ensureVisible(find.text('Delete Account'));
      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to delete account. Please try again.'),
        findsOneWidget,
      );
    });


    testWidgets('renders profile avatar placeholder when no image',
        (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.person), findsWidgets);
    });

    testWidgets('renders menu icons', (tester) async {
      await tester.pumpScreen(
        const MyProfileScreen(name: 'John', role: 'patient'),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.byIcon(Icons.favorite_outline), findsOneWidget);
      expect(find.byIcon(Icons.privacy_tip_outlined), findsOneWidget);
      expect(find.byIcon(Icons.help_outline), findsOneWidget);
      expect(find.byIcon(Icons.logout), findsOneWidget);
    });
  });
}
