import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/models/content_model.dart';

// ignore: subtype_of_sealed_class
class MockDocumentSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  group('ContentModel', () {
    group('fromDoc', () {
      test('creates from complete document', () {
        final doc = MockDocumentSnapshot();
        final date = DateTime(2024, 6, 15);

        when(() => doc.id).thenReturn('content-1');
        when(() => doc.data()).thenReturn({
          'title': 'Test Article',
          'category': 'Health',
          'body': 'Article body text',
          'type': 'article',
          'imageUrl': 'https://example.com/img.jpg',
          'videoUrl': 'https://example.com/vid.mp4',
          'authorId': 'author-1',
          'authorName': 'Dr. Smith',
          'authorSpecialization': 'Cardiology',
          'authorProfileImageUrl': 'https://example.com/profile.jpg',
          'createdAt': Timestamp.fromDate(date),
          'likeCount': 42,
          'likedBy': ['user-1', 'user-2'],
        });

        final model = ContentModel.fromDoc(doc);

        expect(model.id, 'content-1');
        expect(model.title, 'Test Article');
        expect(model.category, 'Health');
        expect(model.body, 'Article body text');
        expect(model.type, 'article');
        expect(model.imageUrl, 'https://example.com/img.jpg');
        expect(model.videoUrl, 'https://example.com/vid.mp4');
        expect(model.authorId, 'author-1');
        expect(model.authorName, 'Dr. Smith');
        expect(model.authorSpecialization, 'Cardiology');
        expect(model.authorProfileImageUrl, 'https://example.com/profile.jpg');
        expect(model.createdAt, date);
        expect(model.likeCount, 42);
        expect(model.likedBy, ['user-1', 'user-2']);
      });

      test('uses defaults for missing fields', () {
        final doc = MockDocumentSnapshot();
        when(() => doc.id).thenReturn('content-2');
        when(() => doc.data()).thenReturn({});

        final model = ContentModel.fromDoc(doc);

        expect(model.id, 'content-2');
        expect(model.title, '');
        expect(model.category, '');
        expect(model.body, '');
        expect(model.type, 'article');
        expect(model.imageUrl, isNull);
        expect(model.videoUrl, isNull);
        expect(model.authorId, '');
        expect(model.authorName, '');
        expect(model.authorSpecialization, isNull);
        expect(model.authorProfileImageUrl, isNull);
        expect(model.likeCount, 0);
        expect(model.likedBy, isEmpty);
      });

      test('handles null createdAt with fallback', () {
        final doc = MockDocumentSnapshot();
        when(() => doc.id).thenReturn('c-3');
        when(() => doc.data()).thenReturn({'createdAt': null});

        final before = DateTime.now();
        final model = ContentModel.fromDoc(doc);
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
      test('includes required fields and excludes null optionals', () {
        final model = ContentModel(
          id: 'c-1',
          title: 'Title',
          category: 'Cat',
          body: 'Body',
          type: 'article',
          authorId: 'a-1',
          authorName: 'Author',
          createdAt: DateTime(2024, 1, 1),
        );

        final map = model.toMap();
        expect(map['title'], 'Title');
        expect(map['category'], 'Cat');
        expect(map['body'], 'Body');
        expect(map['type'], 'article');
        expect(map['authorId'], 'a-1');
        expect(map['authorName'], 'Author');
        expect(map['likeCount'], 0);
        expect(map['likedBy'], isEmpty);
        expect(map.containsKey('imageUrl'), false);
        expect(map.containsKey('videoUrl'), false);
        expect(map.containsKey('authorSpecialization'), false);
        expect(map.containsKey('authorProfileImageUrl'), false);
      });

      test('includes optional fields when present', () {
        final model = ContentModel(
          id: 'c-1',
          title: 'Title',
          category: 'Cat',
          body: 'Body',
          type: 'video',
          imageUrl: 'img.jpg',
          videoUrl: 'vid.mp4',
          authorId: 'a-1',
          authorName: 'Author',
          authorSpecialization: 'Spec',
          authorProfileImageUrl: 'profile.jpg',
          createdAt: DateTime(2024, 1, 1),
          likeCount: 5,
          likedBy: ['u1'],
        );

        final map = model.toMap();
        expect(map['imageUrl'], 'img.jpg');
        expect(map['videoUrl'], 'vid.mp4');
        expect(map['authorSpecialization'], 'Spec');
        expect(map['authorProfileImageUrl'], 'profile.jpg');
        expect(map['likeCount'], 5);
        expect(map['likedBy'], ['u1']);
      });
    });

    group('isLikedBy', () {
      test('returns true when user is in likedBy', () {
        final model = ContentModel(
          id: '1',
          title: '',
          category: '',
          body: '',
          type: '',
          authorId: '',
          authorName: '',
          createdAt: DateTime.now(),
          likedBy: ['user-1', 'user-2'],
        );
        expect(model.isLikedBy('user-1'), true);
      });

      test('returns false when user is not in likedBy', () {
        final model = ContentModel(
          id: '1',
          title: '',
          category: '',
          body: '',
          type: '',
          authorId: '',
          authorName: '',
          createdAt: DateTime.now(),
          likedBy: ['user-1'],
        );
        expect(model.isLikedBy('user-3'), false);
      });

      test('returns false for empty likedBy', () {
        final model = ContentModel(
          id: '1',
          title: '',
          category: '',
          body: '',
          type: '',
          authorId: '',
          authorName: '',
          createdAt: DateTime.now(),
        );
        expect(model.isLikedBy('anyone'), false);
      });
    });

    group('timeAgo', () {
      ContentModel modelWithDate(DateTime date) => ContentModel(
            id: '1',
            title: '',
            category: '',
            body: '',
            type: '',
            authorId: '',
            authorName: '',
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
            DateTime.now().subtract(const Duration(days: 60)),
          ).timeAgo,
          '2mo ago',
        );
      });

      test('returns days ago', () {
        expect(
          modelWithDate(
            DateTime.now().subtract(const Duration(days: 5)),
          ).timeAgo,
          '5d ago',
        );
      });

      test('returns hours ago', () {
        expect(
          modelWithDate(
            DateTime.now().subtract(const Duration(hours: 3)),
          ).timeAgo,
          '3h ago',
        );
      });

      test('returns minutes ago', () {
        expect(
          modelWithDate(
            DateTime.now().subtract(const Duration(minutes: 10)),
          ).timeAgo,
          '10m ago',
        );
      });

      test('returns just now', () {
        expect(modelWithDate(DateTime.now()).timeAgo, 'just now');
      });
    });

    group('likesFormatted', () {
      ContentModel modelWithLikes(int count) => ContentModel(
            id: '1',
            title: '',
            category: '',
            body: '',
            type: '',
            authorId: '',
            authorName: '',
            createdAt: DateTime.now(),
            likeCount: count,
          );

      test('formats thousands with k suffix', () {
        expect(modelWithLikes(1500).likesFormatted, '1.5k');
      });

      test('formats exactly 1000', () {
        expect(modelWithLikes(1000).likesFormatted, '1.0k');
      });

      test('returns raw count below 1000', () {
        expect(modelWithLikes(42).likesFormatted, '42');
      });

      test('returns 0 for zero likes', () {
        expect(modelWithLikes(0).likesFormatted, '0');
      });

      test('returns 999 for 999 likes', () {
        expect(modelWithLikes(999).likesFormatted, '999');
      });
    });
  });
}
