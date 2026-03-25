import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationDataProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  Future<void> createNotification(Map<String, dynamic> data) {
    return _notifications.add(data);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsStream(
      String recipientId) {
    return _notifications
        .where('recipientId', isEqualTo: recipientId)
        .snapshots();
  }

  Future<void> markAsRead(String notificationId) {
    return _notifications.doc(notificationId).update({'read': true});
  }

  Future<void> markAllAsRead(String recipientId) async {
    final snap = await _notifications
        .where('recipientId', isEqualTo: recipientId)
        .where('read', isEqualTo: false)
        .get();
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true});
    }
    return batch.commit();
  }

  Future<void> deleteNotification(String notificationId) {
    return _notifications.doc(notificationId).delete();
  }
}
