import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/comment_model.dart';
import '../../models/content_model.dart';
import '../data_provider/content_data_provider.dart';

class ContentRepository {
  final ContentDataProvider _dataProvider;

  ContentRepository({ContentDataProvider? dataProvider})
      : _dataProvider = dataProvider ?? ContentDataProvider();

  Stream<List<ContentModel>> postsStream() {
    return _dataProvider.postsStream().map((snapshot) =>
        snapshot.docs.map((doc) => ContentModel.fromDoc(doc)).toList());
  }

  Stream<List<ContentModel>> postsByTypeStream(String type) {
    return _dataProvider.postsByTypeStream(type).map((snapshot) =>
        snapshot.docs.map((doc) => ContentModel.fromDoc(doc)).toList());
  }

  Stream<List<ContentModel>> postsByAuthorStream(String authorId) {
    return _dataProvider.postsByAuthorStream(authorId).map((snapshot) {
      final posts =
          snapshot.docs.map((doc) => ContentModel.fromDoc(doc)).toList();
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return posts;
    });
  }

  String _bytesToDataUri(Uint8List bytes, String mimeType) {
    return 'data:$mimeType;base64,${base64Encode(bytes)}';
  }

  Future<String> createPost({
    required String title,
    required String category,
    required String body,
    required String type,
    required String authorId,
    required String authorName,
    String? authorSpecialization,
    String? authorProfileImageUrl,
    Uint8List? imageBytes,
    String? imageName,
    Uint8List? videoBytes,
    String? videoName,
  }) async {
    String? imageUrl;

    if (imageBytes != null && imageName != null) {
      imageUrl = _bytesToDataUri(imageBytes, 'image/jpeg');
    }

    final docRef = await _dataProvider.createPost({
      'title': title,
      'category': category,
      'body': body,
      'type': type,
      'imageUrl': imageUrl,
      'authorId': authorId,
      'authorName': authorName,
      'authorSpecialization': authorSpecialization,
      'authorProfileImageUrl': authorProfileImageUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'likeCount': 0,
      'likedBy': [],
    });
    return docRef.id;
  }

  Future<void> updatePost({
    required String id,
    required Map<String, dynamic> data,
    Uint8List? newImageBytes,
    String? newImageName,
    Uint8List? newVideoBytes,
    String? newVideoName,
    String? oldImageUrl,
    String? oldVideoUrl,
  }) async {
    if (newImageBytes != null && newImageName != null) {
      data['imageUrl'] = _bytesToDataUri(newImageBytes, 'image/jpeg');
    }

    await _dataProvider.updatePost(id, data);
  }

  Future<void> deletePost(String id,
      {String? imageUrl, String? videoUrl}) async {
    await _dataProvider.deletePost(id);
  }

  Future<void> toggleLike(String postId, String userId) =>
      _dataProvider.toggleLike(postId, userId);

  Future<List<Map<String, dynamic>>> getProviders() async {
    final docs = await _dataProvider.getProviders();
    return docs.map((d) => d.data()).toList();
  }

  // --- Comments ---

  Stream<List<CommentModel>> commentsStream(String postId) {
    return _dataProvider.commentsStream(postId).map((snapshot) =>
        snapshot.docs.map((doc) => CommentModel.fromDoc(doc)).toList());
  }

  Future<void> addComment({
    required String postId,
    required String authorId,
    required String authorName,
    String? authorProfileImageUrl,
    required String text,
  }) {
    final data = <String, dynamic>{
      'authorId': authorId,
      'authorName': authorName,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (authorProfileImageUrl != null) {
      data['authorProfileImageUrl'] = authorProfileImageUrl;
    }
    return _dataProvider.addComment(postId, data);
  }

  Future<void> deleteComment(String postId, String commentId) =>
      _dataProvider.deleteComment(postId, commentId);
}
