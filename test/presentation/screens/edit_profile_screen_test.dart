import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/presentation/screens/edit_profile_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('EditProfileScreen', () {
    testWidgets('renders header', (tester) async {
      await tester.pumpScreen(
        const EditProfileScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios), findsOneWidget);
    });

    testWidgets('renders form labels', (tester) async {
      await tester.pumpScreen(
        const EditProfileScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Date Of Birth'), findsOneWidget);
    });

    testWidgets('renders update button', (tester) async {
      await tester.pumpScreen(
        const EditProfileScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Update Profile'), findsOneWidget);
    });

    testWidgets('renders camera icon for profile image', (tester) async {
      await tester.pumpScreen(
        const EditProfileScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.camera_alt), findsOneWidget);
    });

    testWidgets('renders person icon when no image', (tester) async {
      await tester.pumpScreen(
        const EditProfileScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.person), findsWidgets);
    });

    testWidgets('shows validation on empty name', (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.currentUser).thenReturn(null);

      await tester.pumpScreen(
        const EditProfileScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      final nameField = find.byType(TextField).first;
      await tester.enterText(nameField, '');

      await tester.ensureVisible(find.text('Update Profile'));
      await tester.tap(find.text('Update Profile'));
      await tester.pump();

      expect(find.text('Name cannot be empty'), findsOneWidget);
    });

    testWidgets('renders date of birth hint', (tester) async {
      await tester.pumpScreen(
        const EditProfileScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('DD / MM / YYYY'), findsOneWidget);
    });

    testWidgets('renders text fields for input', (tester) async {
      await tester.pumpScreen(
        const EditProfileScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byType(TextField), findsWidgets);
    });
  });
}
