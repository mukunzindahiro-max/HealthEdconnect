import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/presentation/screens/email_verification_screen.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('EmailVerificationScreen', () {
    late MockAuthRepository mockAuth;

    setUp(() {
      mockAuth = MockAuthRepository();
      when(() => mockAuth.currentUser).thenReturn(null);
      when(() => mockAuth.isEmailVerified).thenReturn(false);
      when(() => mockAuth.reloadUser()).thenAnswer((_) async {});
      when(() => mockAuth.signOut()).thenAnswer((_) async {});
      when(() => mockAuth.sendEmailVerification()).thenAnswer((_) async {});
    });

    testWidgets('renders verification UI', (tester) async {
      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      expect(find.text('Verify Your Email'), findsOneWidget);
      expect(find.text('We have sent a verification email to'), findsOneWidget);
      expect(find.text('Waiting for verification...'), findsOneWidget);
      expect(find.byIcon(Icons.mail_outline_rounded), findsOneWidget);
    });

    testWidgets('renders resend button', (tester) async {
      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      expect(find.text('Resend Verification Email'), findsOneWidget);
    });

    testWidgets('shows back arrow', (tester) async {
      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      expect(find.byIcon(Icons.arrow_back_ios), findsOneWidget);
    });

    testWidgets('displays email link instruction text', (tester) async {
      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      expect(
        find.text('Please check your inbox and click the verification link to continue.'),
        findsOneWidget,
      );
    });

    testWidgets('shows waiting indicator', (tester) async {
      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('resend button is enabled initially', (tester) async {
      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('renders resend button text correctly', (tester) async {
      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      expect(
        find.text('Resend Verification Email'),
        findsOneWidget,
      );
    });

    testWidgets('renders progress indicator for waiting', (tester) async {
      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Waiting for verification...'), findsOneWidget);
    });

    testWidgets('displays user email from mock', (tester) async {
      final mockUser = MockFirebaseUser();
      when(() => mockUser.uid).thenReturn('test-uid');
      when(() => mockUser.email).thenReturn('user@example.com');
      when(() => mockAuth.currentUser).thenReturn(mockUser);

      await tester.pumpScreen(
        const EmailVerificationScreen(),
        overrides: buildOverrides(authRepo: mockAuth),
      );

      expect(find.text('user@example.com'), findsOneWidget);
    });
  });
}
