import 'package:cloud_firestore/cloud_firestore.dart';

class ContentDataProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');

  Future<DocumentReference> createPost(Map<String, dynamic> data) {
    return _posts.add(data);
  }

  Future<void> updatePost(String id, Map<String, dynamic> data) {
    return _posts.doc(id).update(data);
  }

  Future<void> deletePost(String id) async {
    final commentsSnap = await _posts.doc(id).collection('comments').get();
    for (final doc in commentsSnap.docs) {
      await doc.reference.delete();
    }
    return _posts.doc(id).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> postsStream() {
    return _posts.orderBy('createdAt', descending: true).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> postsByTypeStream(String type) {
    return _posts
        .where('type', isEqualTo: type)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> postsByAuthorStream(
      String authorId) {
    return _posts.where('authorId', isEqualTo: authorId).snapshots();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      getProviders() async {
    final snap = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'provider')
        .get();
    return snap.docs;
  }

  Future<void> toggleLike(String postId, String userId) {
    return _firestore.runTransaction((transaction) async {
      final docRef = _posts.doc(postId);
      final snapshot = await transaction.get(docRef);
      final likedBy = List<String>.from(snapshot.data()?['likedBy'] ?? []);

      if (likedBy.contains(userId)) {
        transaction.update(docRef, {
          'likedBy': FieldValue.arrayRemove([userId]),
          'likeCount': FieldValue.increment(-1),
        });
      } else {
        transaction.update(docRef, {
          'likedBy': FieldValue.arrayUnion([userId]),
          'likeCount': FieldValue.increment(1),
        });
      }
    });
  }


  CollectionReference<Map<String, dynamic>> _commentsRef(String postId) =>
      _posts.doc(postId).collection('comments');

  Stream<QuerySnapshot<Map<String, dynamic>>> commentsStream(String postId) {
    return _commentsRef(postId)
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  Future<DocumentReference> addComment(
      String postId, Map<String, dynamic> data) {
    return _commentsRef(postId).add(data);
  }

  Future<void> deleteComment(String postId, String commentId) {
    return _commentsRef(postId).doc(commentId).delete();
  }
}
