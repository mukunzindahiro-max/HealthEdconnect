import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/models/notification_model.dart';

// ignore: subtype_of_sealed_class
class MockDocumentSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  group('NotificationModel', () {
    group('fromDoc', () {
      test('creates from complete document', () {
        final doc = MockDocumentSnapshot();
        final date = DateTime(2024, 5, 10);

        when(() => doc.id).thenReturn('notif-1');
        when(() => doc.data()).thenReturn({
          'recipientId': 'user-1',
          'senderId': 'user-2',
          'senderName': 'Alice',
          'senderProfileImageUrl': 'https://example.com/alice.jpg',
          'postId': 'post-1',
          'postTitle': 'Test Post',
          'type': 'comment',
          'message': 'commented on your post',
          'read': true,
          'createdAt': Timestamp.fromDate(date),
        });

        final model = NotificationModel.fromDoc(doc);

        expect(model.id, 'notif-1');
        expect(model.recipientId, 'user-1');
        expect(model.senderId, 'user-2');
        expect(model.senderName, 'Alice');
        expect(model.senderProfileImageUrl, 'https://example.com/alice.jpg');
        expect(model.postId, 'post-1');
        expect(model.postTitle, 'Test Post');
        expect(model.type, 'comment');
        expect(model.message, 'commented on your post');
        expect(model.read, true);
        expect(model.createdAt, date);
      });

      test('uses defaults for missing fields', () {
        final doc = MockDocumentSnapshot();
        when(() => doc.id).thenReturn('notif-2');
        when(() => doc.data()).thenReturn({});

        final model = NotificationModel.fromDoc(doc);

        expect(model.id, 'notif-2');
        expect(model.recipientId, '');
        expect(model.senderId, '');
        expect(model.senderName, '');
        expect(model.senderProfileImageUrl, isNull);
        expect(model.postId, '');
        expect(model.postTitle, '');
        expect(model.type, 'comment');
        expect(model.message, '');
        expect(model.read, false);
      });

      test('handles null createdAt with fallback', () {
        final doc = MockDocumentSnapshot();
        when(() => doc.id).thenReturn('n-3');
        when(() => doc.data()).thenReturn({'createdAt': null});

        final before = DateTime.now();
        final model = NotificationModel.fromDoc(doc);
        final after = DateTime.now();

        expect(
          model.createdAt
              .isAfter(before.subtract(const Duration(seconds: 1))),
          true,
        );
        expect(
          model.createdAt.isBefore(after.add(const Duration(seconds: 1))),
          true,
        );
      });
    });

    group('timeAgo', () {
      NotificationModel makeModel(DateTime date) => NotificationModel(
            id: '1',
            recipientId: '',
            senderId: '',
            senderName: '',
            postId: '',
            postTitle: '',
            type: '',
            message: '',
            createdAt: date,
          );

      test('returns years ago', () {
        expect(
          makeModel(DateTime.now().subtract(const Duration(days: 730))).timeAgo,
          '2y ago',
        );
      });

      test('returns months ago', () {
        expect(
          makeModel(DateTime.now().subtract(const Duration(days: 90))).timeAgo,
          '3mo ago',
        );
      });

      test('returns days ago', () {
        expect(
          makeModel(DateTime.now().subtract(const Duration(days: 7))).timeAgo,
          '7d ago',
        );
      });

      test('returns hours ago', () {
        expect(
          makeModel(DateTime.now().subtract(const Duration(hours: 2))).timeAgo,
          '2h ago',
        );
      });

      test('returns minutes ago', () {
        expect(
          makeModel(DateTime.now().subtract(const Duration(minutes: 30))).timeAgo,
          '30m ago',
        );
      });

      test('returns just now', () {
        expect(makeModel(DateTime.now()).timeAgo, 'just now');
      });
    });

    group('dateLabel', () {
      NotificationModel makeModel(DateTime date) => NotificationModel(
            id: '1',
            recipientId: '',
            senderId: '',
            senderName: '',
            postId: '',
            postTitle: '',
            type: '',
            message: '',
            createdAt: date,
          );

      test('returns Today for today', () {
        expect(makeModel(DateTime.now()).dateLabel, 'Today');
      });

      test('returns Yesterday for yesterday', () {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        expect(makeModel(yesterday).dateLabel, 'Yesterday');
      });

      test('returns formatted date for older dates', () {
        expect(makeModel(DateTime(2024, 3, 15)).dateLabel, '15/3/2024');
      });

      test('returns formatted date for 2 days ago', () {
        final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
        final label = makeModel(twoDaysAgo).dateLabel;
        expect(
          label,
          '${twoDaysAgo.day}/${twoDaysAgo.month}/${twoDaysAgo.year}',
        );
      });
    });
  });
}
