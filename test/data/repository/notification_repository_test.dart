import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/data/data_provider/notification_data_provider.dart';
import 'package:healthedconnectapp/data/repository/notification_repository.dart';
import 'package:healthedconnectapp/models/notification_model.dart';

class MockNotificationDataProvider extends Mock
    implements NotificationDataProvider {}

class MockQuerySnapshot extends Mock
    implements QuerySnapshot<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockQueryDocumentSnapshot extends Mock
    implements QueryDocumentSnapshot<Map<String, dynamic>> {}

void main() {
  late MockNotificationDataProvider mockDataProvider;
  late FakeFirebaseFirestore fakeFirestore;
  late NotificationRepository repository;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    mockDataProvider = MockNotificationDataProvider();
    fakeFirestore = FakeFirebaseFirestore();
    repository = NotificationRepository(
      dataProvider: mockDataProvider,
      firestore: fakeFirestore,
    );
  });

  group('constructor', () {
    test('accepts custom data provider and firestore', () {
      final repo = NotificationRepository(
        dataProvider: mockDataProvider,
        firestore: fakeFirestore,
      );
      expect(repo, isNotNull);
    });
  });

  group('notificationsStream', () {
    test('returns notifications sorted by createdAt descending', () async {
      final doc1 = MockQueryDocumentSnapshot();
      final doc2 = MockQueryDocumentSnapshot();
      final snapshot = MockQuerySnapshot();

      final olderDate = DateTime(2024, 1, 1);
      final newerDate = DateTime(2024, 6, 15);

      when(() => doc1.id).thenReturn('notif-1');
      when(() => doc1.data()).thenReturn({
        'recipientId': 'user1',
        'senderId': 'user2',
        'senderName': 'Alice',
        'postId': 'post1',
        'postTitle': 'First Post',
        'type': 'comment',
        'message': 'commented on your post',
        'read': false,
        'createdAt': Timestamp.fromDate(olderDate),
      });

      when(() => doc2.id).thenReturn('notif-2');
      when(() => doc2.data()).thenReturn({
        'recipientId': 'user1',
        'senderId': 'user3',
        'senderName': 'Bob',
        'postId': 'post2',
        'postTitle': 'Second Post',
        'type': 'like',
        'message': 'liked your post',
        'read': true,
        'createdAt': Timestamp.fromDate(newerDate),
      });

      when(() => snapshot.docs).thenReturn([doc1, doc2]);
      when(() => mockDataProvider.notificationsStream('user1'))
          .thenAnswer((_) => Stream.value(snapshot));

      final result = await repository.notificationsStream('user1').first;

      expect(result, isA<List<NotificationModel>>());
      expect(result.length, 2);
      expect(result.first.id, 'notif-2');
      expect(result.last.id, 'notif-1');
      verify(() => mockDataProvider.notificationsStream('user1')).called(1);
    });

    test('returns empty list when no notifications exist', () async {
      final snapshot = MockQuerySnapshot();
      when(() => snapshot.docs).thenReturn([]);
      when(() => mockDataProvider.notificationsStream('user1'))
          .thenAnswer((_) => Stream.value(snapshot));

      final result = await repository.notificationsStream('user1').first;

      expect(result, isEmpty);
    });

    test('returns single notification without sorting issues', () async {
      final doc = MockQueryDocumentSnapshot();
      final snapshot = MockQuerySnapshot();

      when(() => doc.id).thenReturn('only-notif');
      when(() => doc.data()).thenReturn({
        'recipientId': 'user1',
        'senderId': 'user2',
        'senderName': 'Alice',
        'postId': 'post1',
        'postTitle': 'A Post',
        'type': 'comment',
        'message': 'commented on your post',
        'read': false,
        'createdAt': Timestamp.fromDate(DateTime(2024, 3, 10)),
      });

      when(() => snapshot.docs).thenReturn([doc]);
      when(() => mockDataProvider.notificationsStream('user1'))
          .thenAnswer((_) => Stream.value(snapshot));

      final result = await repository.notificationsStream('user1').first;

      expect(result.length, 1);
      expect(result.first.id, 'only-notif');
    });
  });

  group('sendCommentNotification', () {
    test('does nothing when sender is the recipient', () async {
      await repository.sendCommentNotification(
        recipientId: 'user1',
        senderId: 'user1',
        senderName: 'Self',
        postId: 'post1',
        postTitle: 'My Post',
      );

      verifyNever(() => mockDataProvider.createNotification(any()));
    });

    test('creates notification with correct data', () async {
      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.sendCommentNotification(
        recipientId: 'user1',
        senderId: 'user2',
        senderName: 'Alice',
        postId: 'post1',
        postTitle: 'A Great Post',
      );

      final captured = verify(
        () => mockDataProvider.createNotification(captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(captured['recipientId'], 'user1');
      expect(captured['senderId'], 'user2');
      expect(captured['senderName'], 'Alice');
      expect(captured['postId'], 'post1');
      expect(captured['postTitle'], 'A Great Post');
      expect(captured['type'], 'comment');
      expect(captured['message'], 'commented on your post');
      expect(captured['read'], false);
      expect(captured['createdAt'], isA<FieldValue>());
      expect(captured.containsKey('senderProfileImageUrl'), false);
    });

    test('includes senderProfileImageUrl when provided', () async {
      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.sendCommentNotification(
        recipientId: 'user1',
        senderId: 'user2',
        senderName: 'Alice',
        senderProfileImageUrl: 'https://example.com/avatar.png',
        postId: 'post1',
        postTitle: 'A Great Post',
      );

      final captured = verify(
        () => mockDataProvider.createNotification(captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(
        captured['senderProfileImageUrl'],
        'https://example.com/avatar.png',
      );
    });
  });

  group('sendLikeNotification', () {
    test('does nothing when sender is the recipient', () async {
      await repository.sendLikeNotification(
        recipientId: 'user1',
        senderId: 'user1',
        senderName: 'Self',
        postId: 'post1',
        postTitle: 'My Post',
      );

      verifyNever(() => mockDataProvider.createNotification(any()));
    });

    test('creates notification with correct data', () async {
      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.sendLikeNotification(
        recipientId: 'user1',
        senderId: 'user2',
        senderName: 'Bob',
        postId: 'post1',
        postTitle: 'Nice Article',
      );

      final captured = verify(
        () => mockDataProvider.createNotification(captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(captured['recipientId'], 'user1');
      expect(captured['senderId'], 'user2');
      expect(captured['senderName'], 'Bob');
      expect(captured['postId'], 'post1');
      expect(captured['postTitle'], 'Nice Article');
      expect(captured['type'], 'like');
      expect(captured['message'], 'liked your post');
      expect(captured['read'], false);
      expect(captured['createdAt'], isA<FieldValue>());
      expect(captured.containsKey('senderProfileImageUrl'), false);
    });

    test('includes senderProfileImageUrl when provided', () async {
      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.sendLikeNotification(
        recipientId: 'user1',
        senderId: 'user2',
        senderName: 'Bob',
        senderProfileImageUrl: 'https://example.com/bob.png',
        postId: 'post1',
        postTitle: 'Nice Article',
      );

      final captured = verify(
        () => mockDataProvider.createNotification(captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(
        captured['senderProfileImageUrl'],
        'https://example.com/bob.png',
      );
    });
  });

  group('notifyBookmarkUsers', () {
    test('sends notification to each bookmarked user', () async {
      await fakeFirestore.collection('bookmarks').add({
        'authorId': 'author1',
        'userId': 'user-a',
      });
      await fakeFirestore.collection('bookmarks').add({
        'authorId': 'author1',
        'userId': 'user-b',
      });

      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.notifyBookmarkUsers(
        authorId: 'author1',
        authorName: 'Dr. Smith',
        postId: 'post-123',
        postTitle: 'New Research',
      );

      verify(() => mockDataProvider.createNotification(any())).called(2);
    });

    test('sends correct data for each user', () async {
      await fakeFirestore.collection('bookmarks').add({
        'authorId': 'author1',
        'userId': 'user-a',
      });

      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.notifyBookmarkUsers(
        authorId: 'author1',
        authorName: 'Dr. Smith',
        postId: 'post-123',
        postTitle: 'New Research',
      );

      final captured = verify(
        () => mockDataProvider.createNotification(captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(captured['recipientId'], 'user-a');
      expect(captured['senderId'], 'author1');
      expect(captured['senderName'], 'Dr. Smith');
      expect(captured['postId'], 'post-123');
      expect(captured['postTitle'], 'New Research');
      expect(captured['type'], 'new_content');
      expect(captured['message'], 'published new content');
      expect(captured['read'], false);
      expect(captured.containsKey('senderProfileImageUrl'), false);
    });

    test('includes authorProfileImageUrl when provided', () async {
      await fakeFirestore.collection('bookmarks').add({
        'authorId': 'author1',
        'userId': 'user-a',
      });

      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.notifyBookmarkUsers(
        authorId: 'author1',
        authorName: 'Dr. Smith',
        authorProfileImageUrl: 'https://example.com/smith.png',
        postId: 'post-123',
        postTitle: 'New Research',
      );

      final captured = verify(
        () => mockDataProvider.createNotification(captureAny()),
      ).captured.single as Map<String, dynamic>;

      expect(
        captured['senderProfileImageUrl'],
        'https://example.com/smith.png',
      );
    });

    test('deduplicates users with multiple bookmarks', () async {
      await fakeFirestore.collection('bookmarks').add({
        'authorId': 'author1',
        'userId': 'user-a',
      });
      await fakeFirestore.collection('bookmarks').add({
        'authorId': 'author1',
        'userId': 'user-a',
      });

      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.notifyBookmarkUsers(
        authorId: 'author1',
        authorName: 'Dr. Smith',
        postId: 'post-123',
        postTitle: 'New Research',
      );

      verify(() => mockDataProvider.createNotification(any())).called(1);
    });

    test('does nothing when no bookmarks exist', () async {
      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.notifyBookmarkUsers(
        authorId: 'author1',
        authorName: 'Dr. Smith',
        postId: 'post-123',
        postTitle: 'New Research',
      );

      verifyNever(() => mockDataProvider.createNotification(any()));
    });

    test('ignores bookmarks for other authors', () async {
      await fakeFirestore.collection('bookmarks').add({
        'authorId': 'other-author',
        'userId': 'user-a',
      });

      when(() => mockDataProvider.createNotification(any()))
          .thenAnswer((_) async {});

      await repository.notifyBookmarkUsers(
        authorId: 'author1',
        authorName: 'Dr. Smith',
        postId: 'post-123',
        postTitle: 'New Research',
      );

      verifyNever(() => mockDataProvider.createNotification(any()));
    });
  });

  group('markAsRead', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.markAsRead('notif-1'))
          .thenAnswer((_) async {});

      await repository.markAsRead('notif-1');

      verify(() => mockDataProvider.markAsRead('notif-1')).called(1);
    });
  });

  group('markAllAsRead', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.markAllAsRead('user1'))
          .thenAnswer((_) async {});

      await repository.markAllAsRead('user1');

      verify(() => mockDataProvider.markAllAsRead('user1')).called(1);
    });
  });

  group('deleteNotification', () {
    test('delegates to data provider', () async {
      when(() => mockDataProvider.deleteNotification('notif-1'))
          .thenAnswer((_) async {});

      await repository.deleteNotification('notif-1');

      verify(() => mockDataProvider.deleteNotification('notif-1')).called(1);
    });
  });
}
