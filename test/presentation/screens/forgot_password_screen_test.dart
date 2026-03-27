import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/presentation/screens/forgot_password_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('ForgotPasswordScreen', () {
    testWidgets('renders initial state', (tester) async {
      await tester.pumpScreen(
        const ForgotPasswordScreen(),
        overrides: buildOverrides(),
      );

      expect(find.text('Set Password'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Send Reset Link'), findsOneWidget);
      expect(find.text('Enter your email'), findsOneWidget);
    });

    testWidgets('renders description text', (tester) async {
      await tester.pumpScreen(
        const ForgotPasswordScreen(),
        overrides: buildOverrides(),
      );

      expect(
        find.text('Enter your email address and we will send you a link to reset your password.'),
        findsOneWidget,
      );
    });

    testWidgets('shows back arrow', (tester) async {
      await tester.pumpScreen(
        const ForgotPasswordScreen(),
        overrides: buildOverrides(),
      );

      expect(find.byIcon(Icons.arrow_back_ios), findsOneWidget);
    });

    testWidgets('shows error when email is empty', (tester) async {
      await tester.pumpScreen(
        const ForgotPasswordScreen(),
        overrides: buildOverrides(),
      );

      await tester.tap(find.text('Send Reset Link'));
      await tester.pump();

      expect(find.text('Please enter your email address'), findsOneWidget);
    });

    testWidgets('shows success state after sending email', (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.sendPasswordResetEmail(any()))
          .thenAnswer((_) async => {'success': true});

      await tester.pumpScreen(
        const ForgotPasswordScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.enterText(find.byType(TextField), 'test@test.com');
      await tester.tap(find.text('Send Reset Link'));
      await tester.pumpAndSettle();

      expect(find.text('Back to Login'), findsOneWidget);
      expect(find.text('Resend Email'), findsOneWidget);
      expect(find.byIcon(Icons.mark_email_read_outlined), findsOneWidget);
    });

    testWidgets('shows error on failure', (tester) async {
      final mockAuth = MockAuthRepository();
      when(() => mockAuth.sendPasswordResetEmail(any()))
          .thenAnswer((_) async => {'success': false, 'message': 'User not found'});

      await tester.pumpScreen(
        const ForgotPasswordScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      await tester.enterText(find.byType(TextField), 'bad@test.com');
      await tester.tap(find.text('Send Reset Link'));
      await tester.pumpAndSettle();

      expect(find.text('User not found'), findsOneWidget);
    });
  });
}
