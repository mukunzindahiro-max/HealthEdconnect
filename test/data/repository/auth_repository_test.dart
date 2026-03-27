import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/data/data_provider/auth_data_provider.dart';
import 'package:healthedconnectapp/data/repository/auth_repository.dart';
import 'package:healthedconnectapp/models/user_model.dart';

class MockAuthDataProvider extends Mock implements AuthDataProvider {}

class MockUser extends Mock implements User {}

class MockUserCredential extends Mock implements UserCredential {}

// ignore: subtype_of_sealed_class
class MockDocumentSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

class TestFirebaseAuthException extends FirebaseAuthException {
  TestFirebaseAuthException({required super.code, super.message});
}

void main() {
  late MockAuthDataProvider mockDataProvider;
  late AuthRepository repository;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    mockDataProvider = MockAuthDataProvider();
    repository = AuthRepository(dataProvider: mockDataProvider);
  });

  group('currentUser', () {
    test('returns user from data provider', () {
      final mockUser = MockUser();
      when(() => mockDataProvider.currentUser).thenReturn(mockUser);
      expect(repository.currentUser, mockUser);
    });

    test('returns null when not logged in', () {
      when(() => mockDataProvider.currentUser).thenReturn(null);
      expect(repository.currentUser, isNull);
    });
  });

  group('authStateChanges', () {
    test('delegates to data provider', () {
      final stream = Stream<User?>.value(null);
      when(() => mockDataProvider.authStateChanges).thenAnswer((_) => stream);
      expect(repository.authStateChanges, stream);
    });
  });

  group('isEmailVerified', () {
    test('returns value from data provider', () {
      when(() => mockDataProvider.isEmailVerified).thenReturn(true);
      expect(repository.isEmailVerified, true);
    });

    test('returns false when not verified', () {
      when(() => mockDataProvider.isEmailVerified).thenReturn(false);
      expect(repository.isEmailVerified, false);
    });
  });

  group('signUp', () {
    late MockUserCredential mockCredential;
    late MockUser mockUser;

    setUp(() {
      mockCredential = MockUserCredential();
      mockUser = MockUser();
      when(() => mockUser.uid).thenReturn('new-uid');
      when(() => mockCredential.user).thenReturn(mockUser);

      when(() => mockDataProvider.createUser(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => mockCredential);
      when(() => mockDataProvider.updateDisplayName(any()))
          .thenAnswer((_) async {});
      when(() => mockDataProvider.storeUserData(any(), any()))
          .thenAnswer((_) async {});
      when(() => mockDataProvider.sendEmailVerification())
          .thenAnswer((_) async {});
    });

    test('returns success on valid registration', () async {
      final result = await repository.signUp(
        name: ' John ',
        email: ' john@example.com ',
        password: 'password123',
        role: 'patient',
      );

      expect(result['success'], true);
      verify(() => mockDataProvider.createUser(
            email: 'john@example.com',
            password: 'password123',
          )).called(1);
      verify(() => mockDataProvider.updateDisplayName('John')).called(1);
      verify(() => mockDataProvider.sendEmailVerification()).called(1);
    });

    test('trims name and email', () async {
      await repository.signUp(
        name: '  Dr. Smith  ',
        email: '  smith@hospital.com  ',
        password: 'pass',
        role: 'provider',
      );

      verify(() => mockDataProvider.createUser(
            email: 'smith@hospital.com',
            password: 'pass',
          )).called(1);
      verify(() => mockDataProvider.updateDisplayName('Dr. Smith')).called(1);
    });

    test('stores user data with serverTimestamp and role', () async {
      await repository.signUp(
        name: 'Test',
        email: 'test@test.com',
        password: 'pass',
        role: 'provider',
        specialization: 'Neurology',
      );

      final captured = verify(
        () => mockDataProvider.storeUserData('new-uid', captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(captured['name'], 'Test');
      expect(captured['email'], 'test@test.com');
      expect(captured['role'], 'provider');
      expect(captured['specialization'], 'Neurology');
      expect(captured['createdAt'], isA<FieldValue>());
    });

    test('returns error message on FirebaseAuthException', () async {
      when(() => mockDataProvider.createUser(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(
        TestFirebaseAuthException(code: 'weak-password'),
      );

      final result = await repository.signUp(
        name: 'Test',
        email: 'test@test.com',
        password: '123',
        role: 'patient',
      );

      expect(result['success'], false);
      expect(result['message'], 'The password is too weak.');
    });

    test('returns email-already-in-use error', () async {
      when(() => mockDataProvider.createUser(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(
        TestFirebaseAuthException(code: 'email-already-in-use'),
      );

      final result = await repository.signUp(
        name: 'Test',
        email: 'existing@test.com',
        password: 'pass',
        role: 'patient',
      );

      expect(result['success'], false);
      expect(result['message'], 'An account already exists with this email.');
    });
  });

  group('signIn', () {
    late MockUserCredential mockCredential;
    late MockUser mockUser;
    late MockDocumentSnapshot mockDoc;

    setUp(() {
      mockCredential = MockUserCredential();
      mockUser = MockUser();
      mockDoc = MockDocumentSnapshot();

      when(() => mockUser.uid).thenReturn('user-uid');
      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockDataProvider.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => mockCredential);
    });

    test('returns success with role when email is verified', () async {
      when(() => mockUser.emailVerified).thenReturn(true);
      when(() => mockDataProvider.getUserDoc('user-uid'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(true);
      when(() => mockDoc.data()).thenReturn({
        'uid': 'user-uid',
        'name': 'John',
        'email': 'john@test.com',
        'role': 'provider',
      });

      final result = await repository.signIn(
        email: ' john@test.com ',
        password: 'pass123',
      );

      expect(result['success'], true);
      expect(result['role'], 'provider');
      expect(result['user'], isA<UserModel>());
    });

    test('returns needsVerification when email not verified', () async {
      when(() => mockUser.emailVerified).thenReturn(false);

      final result = await repository.signIn(
        email: 'john@test.com',
        password: 'pass',
      );

      expect(result['success'], false);
      expect(result['needsVerification'], true);
    });

    test('returns default patient role when user doc missing', () async {
      when(() => mockUser.emailVerified).thenReturn(true);
      when(() => mockDataProvider.getUserDoc('user-uid'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(false);

      final result = await repository.signIn(
        email: 'john@test.com',
        password: 'pass',
      );

      expect(result['success'], true);
      expect(result['role'], 'patient');
    });

    test('returns error on FirebaseAuthException', () async {
      when(() => mockDataProvider.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(
        TestFirebaseAuthException(code: 'wrong-password'),
      );

      final result = await repository.signIn(
        email: 'john@test.com',
        password: 'wrong',
      );

      expect(result['success'], false);
      expect(result['message'], 'Incorrect password.');
    });
  });

  group('signInWithGoogle', () {
    test('returns cancelled when credential is null', () async {
      when(() => mockDataProvider.signInWithGoogle())
          .thenAnswer((_) async => null);

      final result = await repository.signInWithGoogle();

      expect(result['success'], false);
      expect(result['message'], 'Google sign-in cancelled');
    });

    test('creates new patient user when no existing data', () async {
      final mockCredential = MockUserCredential();
      final mockUser = MockUser();
      final mockDoc = MockDocumentSnapshot();

      when(() => mockUser.uid).thenReturn('google-uid');
      when(() => mockUser.displayName).thenReturn('Google User');
      when(() => mockUser.email).thenReturn('google@gmail.com');
      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockDataProvider.signInWithGoogle())
          .thenAnswer((_) async => mockCredential);
      when(() => mockDataProvider.getUserDoc('google-uid'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(false);
      when(() => mockDataProvider.storeUserData(any(), any()))
          .thenAnswer((_) async {});

      final result = await repository.signInWithGoogle();

      expect(result['success'], true);
      expect(result['role'], 'patient');
      verify(() => mockDataProvider.storeUserData('google-uid', any()))
          .called(1);
    });

    test('rejects provider role with Google sign-in', () async {
      final mockCredential = MockUserCredential();
      final mockUser = MockUser();
      final mockDoc = MockDocumentSnapshot();

      when(() => mockUser.uid).thenReturn('provider-uid');
      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockDataProvider.signInWithGoogle())
          .thenAnswer((_) async => mockCredential);
      when(() => mockDataProvider.getUserDoc('provider-uid'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(true);
      when(() => mockDoc.data()).thenReturn({
        'uid': 'provider-uid',
        'name': 'Dr. X',
        'email': 'dr@test.com',
        'role': 'provider',
      });
      when(() => mockDataProvider.signOut()).thenAnswer((_) async {});

      final result = await repository.signInWithGoogle();

      expect(result['success'], false);
      expect(result['message'], contains('Care Provider'));
      verify(() => mockDataProvider.signOut()).called(1);
    });

    test('allows existing patient with Google sign-in', () async {
      final mockCredential = MockUserCredential();
      final mockUser = MockUser();
      final mockDoc = MockDocumentSnapshot();

      when(() => mockUser.uid).thenReturn('patient-uid');
      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockDataProvider.signInWithGoogle())
          .thenAnswer((_) async => mockCredential);
      when(() => mockDataProvider.getUserDoc('patient-uid'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(true);
      when(() => mockDoc.data()).thenReturn({
        'uid': 'patient-uid',
        'name': 'Patient',
        'email': 'patient@test.com',
        'role': 'patient',
      });

      final result = await repository.signInWithGoogle();

      expect(result['success'], true);
      expect(result['role'], 'patient');
    });

    test('handles FirebaseAuthException', () async {
      when(() => mockDataProvider.signInWithGoogle())
          .thenThrow(TestFirebaseAuthException(code: 'user-disabled'));

      final result = await repository.signInWithGoogle();

      expect(result['success'], false);
      expect(result['message'], 'This account has been disabled.');
    });

    test('handles generic exception', () async {
      when(() => mockDataProvider.signInWithGoogle())
          .thenThrow(Exception('network error'));

      final result = await repository.signInWithGoogle();

      expect(result['success'], false);
      expect(result['message'], contains('Google sign-in failed'));
    });

    test('handles null displayName and email', () async {
      final mockCredential = MockUserCredential();
      final mockUser = MockUser();
      final mockDoc = MockDocumentSnapshot();

      when(() => mockUser.uid).thenReturn('uid-null');
      when(() => mockUser.displayName).thenReturn(null);
      when(() => mockUser.email).thenReturn(null);
      when(() => mockCredential.user).thenReturn(mockUser);
      when(() => mockDataProvider.signInWithGoogle())
          .thenAnswer((_) async => mockCredential);
      when(() => mockDataProvider.getUserDoc('uid-null'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(false);
      when(() => mockDataProvider.storeUserData(any(), any()))
          .thenAnswer((_) async {});

      final result = await repository.signInWithGoogle();

      expect(result['success'], true);
      final captured = verify(
        () => mockDataProvider.storeUserData('uid-null', captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(captured['name'], '');
      expect(captured['email'], '');
    });
  });

  group('getUserData', () {
    test('returns UserModel when document exists', () async {
      final mockDoc = MockDocumentSnapshot();
      when(() => mockDataProvider.getUserDoc('uid-1'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(true);
      when(() => mockDoc.data()).thenReturn({
        'uid': 'uid-1',
        'name': 'Test',
        'email': 'test@test.com',
        'role': 'patient',
      });

      final user = await repository.getUserData('uid-1');

      expect(user, isNotNull);
      expect(user!.name, 'Test');
    });

    test('returns null when document does not exist', () async {
      final mockDoc = MockDocumentSnapshot();
      when(() => mockDataProvider.getUserDoc('uid-missing'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(false);

      final user = await repository.getUserData('uid-missing');
      expect(user, isNull);
    });

    test('returns null when document data is null', () async {
      final mockDoc = MockDocumentSnapshot();
      when(() => mockDataProvider.getUserDoc('uid-null'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(true);
      when(() => mockDoc.data()).thenReturn(null);

      final user = await repository.getUserData('uid-null');
      expect(user, isNull);
    });
  });

  group('getUserRole', () {
    test('returns role from user data', () async {
      final mockDoc = MockDocumentSnapshot();
      when(() => mockDataProvider.getUserDoc('uid-1'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(true);
      when(() => mockDoc.data()).thenReturn({
        'uid': 'uid-1',
        'name': 'Dr.',
        'email': 'dr@test.com',
        'role': 'provider',
      });

      final role = await repository.getUserRole('uid-1');
      expect(role, 'provider');
    });

    test('returns patient as default when user not found', () async {
      final mockDoc = MockDocumentSnapshot();
      when(() => mockDataProvider.getUserDoc('uid-missing'))
          .thenAnswer((_) async => mockDoc);
      when(() => mockDoc.exists).thenReturn(false);

      final role = await repository.getUserRole('uid-missing');
      expect(role, 'patient');
    });
  });

  group('updateProfile', () {
    test('updates user data', () async {
      when(() => mockDataProvider.updateUserData(any(), any()))
          .thenAnswer((_) async {});

      await repository.updateProfile(
        uid: 'uid-1',
        data: {'phone': '555-1234'},
      );

      verify(() => mockDataProvider.updateUserData(
            'uid-1',
            {'phone': '555-1234'},
          )).called(1);
    });

    test('updates display name when name is in data', () async {
      when(() => mockDataProvider.updateUserData(any(), any()))
          .thenAnswer((_) async {});
      when(() => mockDataProvider.updateDisplayName(any()))
          .thenAnswer((_) async {});

      await repository.updateProfile(
        uid: 'uid-1',
        data: {'name': 'New Name', 'phone': '555'},
      );

      verify(() => mockDataProvider.updateDisplayName('New Name')).called(1);
    });

    test('does not update display name when name absent', () async {
      when(() => mockDataProvider.updateUserData(any(), any()))
          .thenAnswer((_) async {});

      await repository.updateProfile(
        uid: 'uid-1',
        data: {'phone': '555'},
      );

      verifyNever(() => mockDataProvider.updateDisplayName(any()));
    });
  });

  group('deleteAccount', () {
    test('deletes user data and auth account', () async {
      final mockUser = MockUser();
      when(() => mockUser.uid).thenReturn('uid-del');
      when(() => mockDataProvider.currentUser).thenReturn(mockUser);
      when(() => mockDataProvider.deleteUserData(any()))
          .thenAnswer((_) async {});
      when(() => mockDataProvider.deleteAuthAccount())
          .thenAnswer((_) async {});

      await repository.deleteAccount();

      verify(() => mockDataProvider.deleteUserData('uid-del')).called(1);
      verify(() => mockDataProvider.deleteAuthAccount()).called(1);
    });

    test('skips user data deletion when no current user', () async {
      when(() => mockDataProvider.currentUser).thenReturn(null);
      when(() => mockDataProvider.deleteAuthAccount())
          .thenAnswer((_) async {});

      await repository.deleteAccount();

      verifyNever(() => mockDataProvider.deleteUserData(any()));
      verify(() => mockDataProvider.deleteAuthAccount()).called(1);
    });
  });

  group('uploadProfileImage', () {
    test('converts bytes to data URI and updates user data', () async {
      when(() => mockDataProvider.updateUserData(any(), any()))
          .thenAnswer((_) async {});

      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF]);
      final result = await repository.uploadProfileImage(
        uid: 'uid-1',
        bytes: bytes,
      );

      expect(result, startsWith('data:image/jpeg;base64,'));
      verify(() => mockDataProvider.updateUserData('uid-1', any())).called(1);
    });
  });

  group('sendEmailVerification', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.sendEmailVerification())
          .thenAnswer((_) async {});

      await repository.sendEmailVerification();

      verify(() => mockDataProvider.sendEmailVerification()).called(1);
    });
  });

  group('reloadUser', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.reloadUser()).thenAnswer((_) async {});

      await repository.reloadUser();

      verify(() => mockDataProvider.reloadUser()).called(1);
    });
  });

  group('sendPasswordResetEmail', () {
    test('returns success', () async {
      when(() => mockDataProvider.sendPasswordResetEmail(any()))
          .thenAnswer((_) async {});

      final result =
          await repository.sendPasswordResetEmail(' user@test.com ');

      expect(result['success'], true);
      verify(() => mockDataProvider.sendPasswordResetEmail('user@test.com'))
          .called(1);
    });

    test('returns error on FirebaseAuthException', () async {
      when(() => mockDataProvider.sendPasswordResetEmail(any()))
          .thenThrow(TestFirebaseAuthException(code: 'user-not-found'));

      final result =
          await repository.sendPasswordResetEmail('unknown@test.com');

      expect(result['success'], false);
      expect(result['message'], 'No account found with this email.');
    });
  });

  group('signOut', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.signOut()).thenAnswer((_) async {});

      await repository.signOut();

      verify(() => mockDataProvider.signOut()).called(1);
    });
  });

  group('error messages', () {
    setUp(() {
      when(() => mockDataProvider.createUser(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => throw 'overridden per test');
    });

    final errorCases = <String, String>{
      'weak-password': 'The password is too weak.',
      'email-already-in-use': 'An account already exists with this email.',
      'invalid-email': 'The email address is invalid.',
      'user-not-found': 'No account found with this email.',
      'wrong-password': 'Incorrect password.',
      'user-disabled': 'This account has been disabled.',
      'too-many-requests': 'Too many attempts. Please try again later.',
      'invalid-credential': 'Invalid email or password.',
      'requires-recent-login':
          'Please log out and log back in before deleting your account.',
      'unknown-code': 'An error occurred. Please try again.',
    };

    for (final entry in errorCases.entries) {
      test('maps ${entry.key} to correct message', () async {
        when(() => mockDataProvider.createUser(
              email: any(named: 'email'),
              password: any(named: 'password'),
            )).thenThrow(TestFirebaseAuthException(code: entry.key));

        final result = await repository.signUp(
          name: 'T',
          email: 't@t.com',
          password: 'p',
          role: 'patient',
        );

        expect(result['message'], entry.value);
      });
    }
  });
}
