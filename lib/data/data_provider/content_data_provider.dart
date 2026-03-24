import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class ContentDataProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');

  Future<DocumentReference> createPost(Map<String, dynamic> data) {
    return _posts.add(data);
  }

  Future<void> updatePost(String id, Map<String, dynamic> data) {
    return _posts.doc(id).update(data);
  }

  Future<void> deletePost(String id) {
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

  Future<String> uploadFile(String path, Uint8List bytes, String contentType) async {
    final ref = _storage.ref().child(path);
    final metadata = SettableMetadata(contentType: contentType);
    final task = await ref.putData(bytes, metadata);
    return task.ref.getDownloadURL();
  }

  Future<void> deleteFile(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {}
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getProviders() async {
    final snap = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'provider')
        .get();
    return snap.docs;
  }

  Future<void> likePost(String postId) {
    return _posts.doc(postId).update({
      'likeCount': FieldValue.increment(1),
    });
  }
}
