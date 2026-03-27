import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/notification_model.dart';
import '../data_provider/notification_data_provider.dart';

class NotificationRepository {
  final NotificationDataProvider _dataProvider;
  final FirebaseFirestore _firestore;

  NotificationRepository({
    NotificationDataProvider? dataProvider,
    FirebaseFirestore? firestore,
  })  : _dataProvider = dataProvider ?? NotificationDataProvider(),
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<NotificationModel>> notificationsStream(String recipientId) {
    return _dataProvider.notificationsStream(recipientId).map((snapshot) {
      final list = snapshot.docs
          .map((doc) => NotificationModel.fromDoc(doc))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> sendCommentNotification({
    required String recipientId,
    required String senderId,
    required String senderName,
    String? senderProfileImageUrl,
    required String postId,
    required String postTitle,
  }) {
    if (recipientId == senderId) return Future.value();

    final data = <String, dynamic>{
      'recipientId': recipientId,
      'senderId': senderId,
      'senderName': senderName,
      'postId': postId,
      'postTitle': postTitle,
      'type': 'comment',
      'message': 'commented on your post',
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (senderProfileImageUrl != null) {
      data['senderProfileImageUrl'] = senderProfileImageUrl;
    }
    return _dataProvider.createNotification(data);
  }

  Future<void> sendLikeNotification({
    required String recipientId,
    required String senderId,
    required String senderName,
    String? senderProfileImageUrl,
    required String postId,
    required String postTitle,
  }) {
    if (recipientId == senderId) return Future.value();

    final data = <String, dynamic>{
      'recipientId': recipientId,
      'senderId': senderId,
      'senderName': senderName,
      'postId': postId,
      'postTitle': postTitle,
      'type': 'like',
      'message': 'liked your post',
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (senderProfileImageUrl != null) {
      data['senderProfileImageUrl'] = senderProfileImageUrl;
    }
    return _dataProvider.createNotification(data);
  }

  Future<void> notifyBookmarkUsers({
    required String authorId,
    required String authorName,
    String? authorProfileImageUrl,
    required String postId,
    required String postTitle,
  }) async {
    final bookmarksCol =
        _firestore.collection('bookmarks');
    final snap =
        await bookmarksCol.where('authorId', isEqualTo: authorId).get();

    final userIds = snap.docs
        .map((doc) => doc.data()['userId'] as String)
        .toSet();

    for (final uid in userIds) {
      final data = <String, dynamic>{
        'recipientId': uid,
        'senderId': authorId,
        'senderName': authorName,
        'postId': postId,
        'postTitle': postTitle,
        'type': 'new_content',
        'message': 'published new content',
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      };
      if (authorProfileImageUrl != null) {
        data['senderProfileImageUrl'] = authorProfileImageUrl;
      }
      _dataProvider.createNotification(data);
    }
  }

  Future<void> markAsRead(String notificationId) =>
      _dataProvider.markAsRead(notificationId);

  Future<void> markAllAsRead(String recipientId) =>
      _dataProvider.markAllAsRead(recipientId);

  Future<void> deleteNotification(String notificationId) =>
      _dataProvider.deleteNotification(notificationId);
}
