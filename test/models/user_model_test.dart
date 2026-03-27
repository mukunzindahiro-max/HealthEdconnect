import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:healthedconnectapp/models/user_model.dart';

void main() {
  group('UserModel', () {
    group('fromMap', () {
      test('creates from complete map', () {
        final ts = Timestamp.fromDate(DateTime(2024, 1, 15));
        final model = UserModel.fromMap({
          'uid': 'user-1',
          'name': 'John Doe',
          'email': 'john@example.com',
          'role': 'provider',
          'specialization': 'Cardiology',
          'phone': '1234567890',
          'dateOfBirth': '1990-01-01',
          'profileImageUrl': 'https://example.com/photo.jpg',
          'createdAt': ts,
        });

        expect(model.uid, 'user-1');
        expect(model.name, 'John Doe');
        expect(model.email, 'john@example.com');
        expect(model.role, 'provider');
        expect(model.specialization, 'Cardiology');
        expect(model.phone, '1234567890');
        expect(model.dateOfBirth, '1990-01-01');
        expect(model.profileImageUrl, 'https://example.com/photo.jpg');
        expect(model.createdAt, ts.toDate());
      });

      test('uses defaults for missing fields', () {
        final model = UserModel.fromMap({});

        expect(model.uid, '');
        expect(model.name, '');
        expect(model.email, '');
        expect(model.role, 'patient');
        expect(model.specialization, isNull);
        expect(model.phone, isNull);
        expect(model.dateOfBirth, isNull);
        expect(model.profileImageUrl, isNull);
        expect(model.createdAt, isNull);
      });

      test('handles null createdAt', () {
        final model = UserModel.fromMap({
          'uid': 'u1',
          'name': 'A',
          'email': 'a@b.c',
          'role': 'patient',
          'createdAt': null,
        });

        expect(model.createdAt, isNull);
      });
    });

    group('toMap', () {
      test('includes required fields and excludes null optionals', () {
        final model = UserModel(
          uid: 'user-1',
          name: 'John',
          email: 'john@example.com',
          role: 'patient',
        );

        final map = model.toMap();
        expect(map['uid'], 'user-1');
        expect(map['name'], 'John');
        expect(map['email'], 'john@example.com');
        expect(map['role'], 'patient');
        expect(map.containsKey('specialization'), false);
        expect(map.containsKey('phone'), false);
        expect(map.containsKey('dateOfBirth'), false);
        expect(map.containsKey('profileImageUrl'), false);
      });

      test('includes optional fields when present', () {
        final model = UserModel(
          uid: 'user-1',
          name: 'John',
          email: 'john@example.com',
          role: 'provider',
          specialization: 'Cardiology',
          phone: '555-1234',
          dateOfBirth: '1985-06-15',
          profileImageUrl: 'https://example.com/img.jpg',
        );

        final map = model.toMap();
        expect(map['specialization'], 'Cardiology');
        expect(map['phone'], '555-1234');
        expect(map['dateOfBirth'], '1985-06-15');
        expect(map['profileImageUrl'], 'https://example.com/img.jpg');
      });
    });

    group('role helpers', () {
      test('isProvider returns true for provider role', () {
        final model = UserModel(
          uid: '1',
          name: 'A',
          email: 'a@b.c',
          role: 'provider',
        );
        expect(model.isProvider, true);
        expect(model.isPatient, false);
      });

      test('isPatient returns true for patient role', () {
        final model = UserModel(
          uid: '1',
          name: 'A',
          email: 'a@b.c',
          role: 'patient',
        );
        expect(model.isPatient, true);
        expect(model.isProvider, false);
      });

      test('both false for unknown role', () {
        final model = UserModel(
          uid: '1',
          name: 'A',
          email: 'a@b.c',
          role: 'admin',
        );
        expect(model.isPatient, false);
        expect(model.isProvider, false);
      });
    });
  });
}
