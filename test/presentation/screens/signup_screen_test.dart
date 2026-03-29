import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/presentation/screens/signup_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('SignupScreen', () {
    testWidgets('renders all form elements', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Enter E-mail'), findsOneWidget);
      expect(find.text('Enter password'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
    });

    testWidgets('renders role selection', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Patient'), findsOneWidget);
      expect(find.text('Care Provider'), findsOneWidget);
    });

    testWidgets('selecting Care Provider shows specialization dropdown',
        (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      await tester.tap(find.text('Care Provider'));
      await tester.pump();

      expect(find.text('Select Specialization'), findsOneWidget);
    });


    testWidgets('renders Google signup button', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Sign up with Google'), findsOneWidget);
    });

    testWidgets('password toggle shows and hides password', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.visibility_off), findsWidgets);
      await tester.tap(find.byIcon(Icons.visibility_off).first);
      await tester.pump();

      expect(find.byIcon(Icons.visibility), findsWidgets);
    });

    testWidgets('shows error on empty fields', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      final signUpButton = find.text('Sign Up');
      await tester.ensureVisible(signUpButton);
      await tester.pumpAndSettle();
      await tester.tap(signUpButton);
      await tester.pump();

      expect(find.text('Full name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('shows error on password mismatch', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      await tester.enterText(find.byType(TextField).at(0), 'John');
      await tester.enterText(find.byType(TextField).at(1), 'john@email.com');
      await tester.enterText(find.byType(TextField).at(2), 'Password1');
      await tester.enterText(find.byType(TextField).at(3), 'Different1');

      final signUpButton = find.text('Sign Up');
      await tester.ensureVisible(signUpButton);
      await tester.pumpAndSettle();
      await tester.tap(signUpButton);
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('shows error on short password', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      await tester.enterText(find.byType(TextField).at(0), 'John');
      await tester.enterText(find.byType(TextField).at(1), 'john@email.com');
      await tester.enterText(find.byType(TextField).at(2), 'Ab1');
      await tester.enterText(find.byType(TextField).at(3), 'Ab1');

      final signUpButton = find.text('Sign Up');
      await tester.ensureVisible(signUpButton);
      await tester.pumpAndSettle();
      await tester.tap(signUpButton);
      await tester.pump();

      expect(find.text('Must be at least 6 characters'),
          findsOneWidget);
    });

    testWidgets('renders login link', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      expect(find.textContaining('Already have an account?'), findsOneWidget);
      expect(find.text('Log In'), findsOneWidget);
    });

    testWidgets('renders Or divider', (tester) async {
      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Or'), findsOneWidget);
    });


    testWidgets('signup failure shows error message', (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.signUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
            name: any(named: 'name'),
            role: any(named: 'role'),
            specialization: any(named: 'specialization'),
          )).thenAnswer(
              (_) async => {'success': false, 'message': 'Email already in use'});

      await tester.pumpScreen(
        const SignupScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.enterText(find.byType(TextField).at(0), 'John');
      await tester.enterText(
          find.byType(TextField).at(1), 'john@example.com');
      await tester.enterText(find.byType(TextField).at(2), 'Password1');
      await tester.enterText(find.byType(TextField).at(3), 'Password1');

      final signUpButton = find.text('Sign Up');
      await tester.ensureVisible(signUpButton);
      await tester.pumpAndSettle();
      await tester.tap(signUpButton);
      await tester.pump();

      expect(find.text('Email already in use'), findsOneWidget);
    });
  });
}
