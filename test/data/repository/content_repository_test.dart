import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/data/data_provider/content_data_provider.dart';
import 'package:healthedconnectapp/data/repository/content_repository.dart';
import 'package:healthedconnectapp/models/comment_model.dart';
import 'package:healthedconnectapp/models/content_model.dart';

class MockContentDataProvider extends Mock implements ContentDataProvider {}

class MockQuerySnapshot extends Mock
    implements QuerySnapshot<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockQueryDocumentSnapshot extends Mock
    implements QueryDocumentSnapshot<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockDocumentReference extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

void main() {
  late MockContentDataProvider mockDataProvider;
  late ContentRepository repository;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    mockDataProvider = MockContentDataProvider();
    repository = ContentRepository(dataProvider: mockDataProvider);
  });

  MockQueryDocumentSnapshot makePostDoc({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final doc = MockQueryDocumentSnapshot();
    when(() => doc.id).thenReturn(id);
    when(() => doc.data()).thenReturn({
      'title': '',
      'category': '',
      'body': '',
      'type': 'article',
      'authorId': '',
      'authorName': '',
      'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
      'likeCount': 0,
      'likedBy': <String>[],
      ...data,
    });
    return doc;
  }

  group('postsStream', () {
    test('maps snapshot docs to ContentModel list', () async {
      final snapshot = MockQuerySnapshot();
      final doc = makePostDoc(
        id: 'post-1',
        data: {'title': 'First Post', 'authorName': 'Alice'},
      );

      when(() => snapshot.docs).thenReturn([doc]);
      when(() => mockDataProvider.postsStream())
          .thenAnswer((_) => Stream.value(snapshot));

      final result = await repository.postsStream().first;

      expect(result.length, 1);
      expect(result.first, isA<ContentModel>());
      expect(result.first.id, 'post-1');
      expect(result.first.title, 'First Post');
    });

    test('returns empty list when no posts', () async {
      final snapshot = MockQuerySnapshot();
      when(() => snapshot.docs).thenReturn([]);
      when(() => mockDataProvider.postsStream())
          .thenAnswer((_) => Stream.value(snapshot));

      final result = await repository.postsStream().first;
      expect(result, isEmpty);
    });
  });

  group('postsByTypeStream', () {
    test('filters posts by type', () async {
      final snapshot = MockQuerySnapshot();
      final doc = makePostDoc(
        id: 'vid-1',
        data: {'title': 'Video Post', 'type': 'video'},
      );

      when(() => snapshot.docs).thenReturn([doc]);
      when(() => mockDataProvider.postsByTypeStream('video'))
          .thenAnswer((_) => Stream.value(snapshot));

      final result = await repository.postsByTypeStream('video').first;

      expect(result.length, 1);
      expect(result.first.type, 'video');
    });
  });

  group('postsByAuthorStream', () {
    test('returns posts sorted by createdAt descending', () async {
      final snapshot = MockQuerySnapshot();
      final older = makePostDoc(
        id: 'old',
        data: {
          'authorId': 'a1',
          'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        },
      );
      final newer = makePostDoc(
        id: 'new',
        data: {
          'authorId': 'a1',
          'createdAt': Timestamp.fromDate(DateTime(2024, 6, 1)),
        },
      );

      when(() => snapshot.docs).thenReturn([older, newer]);
      when(() => mockDataProvider.postsByAuthorStream('a1'))
          .thenAnswer((_) => Stream.value(snapshot));

      final result = await repository.postsByAuthorStream('a1').first;

      expect(result.length, 2);
      expect(result.first.id, 'new');
      expect(result.last.id, 'old');
    });
  });

  group('createPost', () {
    test('creates post without image', () async {
      final mockRef = MockDocumentReference();
      when(() => mockRef.id).thenReturn('new-post-id');
      when(() => mockDataProvider.createPost(any()))
          .thenAnswer((_) async => mockRef);

      final id = await repository.createPost(
        title: 'New Post',
        category: 'Health',
        body: 'Content here',
        type: 'article',
        authorId: 'author-1',
        authorName: 'Dr. Smith',
      );

      expect(id, 'new-post-id');
      final captured = verify(
        () => mockDataProvider.createPost(captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(captured['title'], 'New Post');
      expect(captured['imageUrl'], isNull);
      expect(captured['likeCount'], 0);
      expect(captured['likedBy'], isEmpty);
    });

    test('creates post with image bytes', () async {
      final mockRef = MockDocumentReference();
      when(() => mockRef.id).thenReturn('img-post-id');
      when(() => mockDataProvider.createPost(any()))
          .thenAnswer((_) async => mockRef);

      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF]);

      final id = await repository.createPost(
        title: 'Image Post',
        category: 'Health',
        body: 'With image',
        type: 'article',
        authorId: 'a-1',
        authorName: 'Author',
        imageBytes: bytes,
        imageName: 'photo.jpg',
      );

      expect(id, 'img-post-id');
      final captured = verify(
        () => mockDataProvider.createPost(captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(captured['imageUrl'], startsWith('data:image/jpeg;base64,'));
    });

    test('includes author specialization and profile image', () async {
      final mockRef = MockDocumentReference();
      when(() => mockRef.id).thenReturn('p-1');
      when(() => mockDataProvider.createPost(any()))
          .thenAnswer((_) async => mockRef);

      await repository.createPost(
        title: 'T',
        category: 'C',
        body: 'B',
        type: 'article',
        authorId: 'a-1',
        authorName: 'Dr.',
        authorSpecialization: 'Cardiology',
        authorProfileImageUrl: 'https://example.com/prof.jpg',
      );

      final captured = verify(
        () => mockDataProvider.createPost(captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(captured['authorSpecialization'], 'Cardiology');
      expect(captured['authorProfileImageUrl'], 'https://example.com/prof.jpg');
    });
  });

  group('updatePost', () {
    test('updates post data without new image', () async {
      when(() => mockDataProvider.updatePost(any(), any()))
          .thenAnswer((_) async {});

      await repository.updatePost(
        id: 'post-1',
        data: {'title': 'Updated Title'},
      );

      verify(() => mockDataProvider.updatePost(
            'post-1',
            {'title': 'Updated Title'},
          )).called(1);
    });

    test('includes new image as data URI when provided', () async {
      when(() => mockDataProvider.updatePost(any(), any()))
          .thenAnswer((_) async {});

      final bytes = Uint8List.fromList([0xFF, 0xD8]);

      await repository.updatePost(
        id: 'post-1',
        data: {'title': 'Updated'},
        newImageBytes: bytes,
        newImageName: 'new.jpg',
      );

      final captured = verify(
        () => mockDataProvider.updatePost('post-1', captureAny()),
      ).captured.single as Map<String, dynamic>;
      expect(captured['imageUrl'], startsWith('data:image/jpeg;base64,'));
      expect(captured['title'], 'Updated');
    });
  });

  group('deletePost', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.deletePost(any()))
          .thenAnswer((_) async {});

      await repository.deletePost('post-1');

      verify(() => mockDataProvider.deletePost('post-1')).called(1);
    });

    test('accepts optional imageUrl and videoUrl params', () async {
      when(() => mockDataProvider.deletePost(any()))
          .thenAnswer((_) async {});

      await repository.deletePost(
        'post-1',
        imageUrl: 'img.jpg',
        videoUrl: 'vid.mp4',
      );

      verify(() => mockDataProvider.deletePost('post-1')).called(1);
    });
  });

  group('toggleLike', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.toggleLike(any(), any()))
          .thenAnswer((_) async {});

      await repository.toggleLike('post-1', 'user-1');

      verify(() => mockDataProvider.toggleLike('post-1', 'user-1')).called(1);
    });
  });

  group('getProviders', () {
    test('returns list of provider data maps', () async {
      final doc1 = MockQueryDocumentSnapshot();
      final doc2 = MockQueryDocumentSnapshot();

      when(() => doc1.data()).thenReturn({
        'name': 'Dr. A',
        'role': 'provider',
      });
      when(() => doc2.data()).thenReturn({
        'name': 'Dr. B',
        'role': 'provider',
      });

      when(() => mockDataProvider.getProviders())
          .thenAnswer((_) async => [doc1, doc2]);

      final result = await repository.getProviders();

      expect(result.length, 2);
      expect(result[0]['name'], 'Dr. A');
      expect(result[1]['name'], 'Dr. B');
    });

    test('returns empty list when no providers', () async {
      when(() => mockDataProvider.getProviders())
          .thenAnswer((_) async => []);

      final result = await repository.getProviders();
      expect(result, isEmpty);
    });
  });

  group('commentsStream', () {
    test('maps snapshot docs to CommentModel list', () async {
      final snapshot = MockQuerySnapshot();
      final doc = MockQueryDocumentSnapshot();

      when(() => doc.id).thenReturn('comment-1');
      when(() => doc.data()).thenReturn({
        'authorId': 'user-1',
        'authorName': 'Alice',
        'text': 'Nice post!',
        'createdAt': Timestamp.fromDate(DateTime(2024, 3, 1)),
      });

      when(() => snapshot.docs).thenReturn([doc]);
      when(() => mockDataProvider.commentsStream('post-1'))
          .thenAnswer((_) => Stream.value(snapshot));

      final result = await repository.commentsStream('post-1').first;

      expect(result.length, 1);
      expect(result.first, isA<CommentModel>());
      expect(result.first.text, 'Nice post!');
    });
  });

  group('addComment', () {
    test('creates comment with correct data', () async {
      when(() => mockDataProvider.addComment(any(), any()))
          .thenAnswer((_) async => MockDocumentReference());

      await repository.addComment(
        postId: 'post-1',
        authorId: 'user-1',
        authorName: 'Alice',
        text: 'Great article!',
      );

      final captured = verify(
        () => mockDataProvider.addComment('post-1', captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(captured['authorId'], 'user-1');
      expect(captured['authorName'], 'Alice');
      expect(captured['text'], 'Great article!');
      expect(captured.containsKey('createdAt'), true);
      expect(captured.containsKey('authorProfileImageUrl'), false);
    });

    test('includes authorProfileImageUrl when provided', () async {
      when(() => mockDataProvider.addComment(any(), any()))
          .thenAnswer((_) async => MockDocumentReference());

      await repository.addComment(
        postId: 'post-1',
        authorId: 'user-1',
        authorName: 'Alice',
        authorProfileImageUrl: 'https://example.com/alice.jpg',
        text: 'Comment',
      );

      final captured = verify(
        () => mockDataProvider.addComment('post-1', captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(
        captured['authorProfileImageUrl'],
        'https://example.com/alice.jpg',
      );
    });
  });

  group('deleteComment', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.deleteComment(any(), any()))
          .thenAnswer((_) async {});

      await repository.deleteComment('post-1', 'comment-1');

      verify(() => mockDataProvider.deleteComment('post-1', 'comment-1'))
          .called(1);
    });
  });
}
