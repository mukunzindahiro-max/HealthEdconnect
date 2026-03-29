import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/presentation/screens/login_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('LoginScreen', () {
    testWidgets('renders login form elements', (tester) async {
      await tester.pumpScreen(
        const LoginScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Welcome Back!'), findsOneWidget);
      expect(find.text('Log In'), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);
    });

    testWidgets('renders email and password text fields', (tester) async {
      await tester.pumpScreen(
        const LoginScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Enter E-mail'), findsOneWidget);
      expect(find.text('Enter password'), findsOneWidget);
    });

    testWidgets('password visibility toggle works', (tester) async {
      await tester.pumpScreen(
        const LoginScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();
      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('shows error when fields are empty', (tester) async {
      await tester.pumpScreen(
        const LoginScreen(),
        overrides: buildOverrides(),
      );

      await tester.tap(find.text('Log In'));
      await tester.pump();
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('shows Or divider and sign up option', (tester) async {
      await tester.pumpScreen(
        const LoginScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Or'), findsOneWidget);
      expect(find.text("Don't have an account?"), findsOneWidget);
    });

    testWidgets('calls signIn on valid login', (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.signIn(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => {'success': true, 'role': 'patient'});

      await tester.pumpScreen(
        const LoginScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.enterText(find.byType(TextField).first, 'test@test.com');
      await tester.enterText(find.byType(TextField).last, 'Password1');
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      verify(() => mockAuth.signIn(email: 'test@test.com', password: 'Password1')).called(1);
    });

    testWidgets('shows error message on login failure', (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.signIn(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => {'success': false, 'message': 'Invalid credentials'});

      await tester.pumpScreen(
        const LoginScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.enterText(find.byType(TextField).first, 'test@test.com');
      await tester.enterText(find.byType(TextField).last, 'Wrong1pwd');
      await tester.tap(find.text('Log In'));
      await tester.pumpAndSettle();

      expect(find.text('Invalid credentials'), findsOneWidget);
    });
  });
}
