import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/models/comment_model.dart';

// ignore: subtype_of_sealed_class
class MockDocumentSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  group('CommentModel', () {
    group('fromDoc', () {
      test('creates from complete document', () {
        final doc = MockDocumentSnapshot();
        final date = DateTime(2024, 3, 20);

        when(() => doc.id).thenReturn('comment-1');
        when(() => doc.data()).thenReturn({
          'authorId': 'user-1',
          'authorName': 'Alice',
          'authorProfileImageUrl': 'https://example.com/alice.jpg',
          'text': 'Great post!',
          'createdAt': Timestamp.fromDate(date),
        });

        final model = CommentModel.fromDoc(doc);

        expect(model.id, 'comment-1');
        expect(model.authorId, 'user-1');
        expect(model.authorName, 'Alice');
        expect(model.authorProfileImageUrl, 'https://example.com/alice.jpg');
        expect(model.text, 'Great post!');
        expect(model.createdAt, date);
      });

      test('uses defaults for missing fields', () {
        final doc = MockDocumentSnapshot();
        when(() => doc.id).thenReturn('comment-2');
        when(() => doc.data()).thenReturn({});

        final model = CommentModel.fromDoc(doc);

        expect(model.id, 'comment-2');
        expect(model.authorId, '');
        expect(model.authorName, '');
        expect(model.authorProfileImageUrl, isNull);
        expect(model.text, '');
      });

      test('handles null createdAt with fallback', () {
        final doc = MockDocumentSnapshot();
        when(() => doc.id).thenReturn('c-3');
        when(() => doc.data()).thenReturn({'createdAt': null});

        final before = DateTime.now();
        final model = CommentModel.fromDoc(doc);
        final after = DateTime.now();

        expect(
          model.createdAt.isAfter(before.subtract(const Duration(seconds: 1))),
          true,
        );
        expect(
          model.createdAt.isBefore(after.add(const Duration(seconds: 1))),
          true,
        );
      });
    });

    group('toMap', () {
      test('includes required fields without profile image', () {
        final model = CommentModel(
          id: 'c-1',
          authorId: 'user-1',
          authorName: 'Bob',
          text: 'Nice!',
          createdAt: DateTime(2024, 1, 1),
        );

        final map = model.toMap();
        expect(map['authorId'], 'user-1');
        expect(map['authorName'], 'Bob');
        expect(map['text'], 'Nice!');
        expect(map.containsKey('createdAt'), true);
        expect(map.containsKey('authorProfileImageUrl'), false);
      });

      test('includes authorProfileImageUrl when present', () {
        final model = CommentModel(
          id: 'c-1',
          authorId: 'user-1',
          authorName: 'Bob',
          authorProfileImageUrl: 'https://example.com/bob.jpg',
          text: 'Nice!',
          createdAt: DateTime(2024, 1, 1),
        );

        final map = model.toMap();
        expect(map['authorProfileImageUrl'], 'https://example.com/bob.jpg');
      });
    });

    group('timeAgo', () {
      CommentModel modelWithDate(DateTime date) => CommentModel(
            id: '1',
            authorId: '',
            authorName: '',
            text: '',
            createdAt: date,
          );

      test('returns years ago', () {
        expect(
          modelWithDate(
            DateTime.now().subtract(const Duration(days: 400)),
          ).timeAgo,
          '1y ago',
        );
      });

      test('returns months ago', () {
        expect(
          modelWithDate(
            DateTime.now().subtract(const Duration(days: 45)),
          ).timeAgo,
          '1mo ago',
        );
      });

      test('returns days ago', () {
        expect(
          modelWithDate(
            DateTime.now().subtract(const Duration(days: 3)),
          ).timeAgo,
          '3d ago',
        );
      });

      test('returns hours ago', () {
        expect(
          modelWithDate(
            DateTime.now().subtract(const Duration(hours: 5)),
          ).timeAgo,
          '5h ago',
        );
      });

      test('returns minutes ago', () {
        expect(
          modelWithDate(
            DateTime.now().subtract(const Duration(minutes: 15)),
          ).timeAgo,
          '15m ago',
        );
      });

      test('returns just now', () {
        expect(modelWithDate(DateTime.now()).timeAgo, 'just now');
      });
    });
  });
}
