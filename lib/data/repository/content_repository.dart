import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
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

  Future<void> createPost({
    required String title,
    required String category,
    required String body,
    required String type,
    required String authorId,
    required String authorName,
    String? authorSpecialization,
    Uint8List? imageBytes,
    String? imageName,
    Uint8List? videoBytes,
    String? videoName,
  }) async {
    String? imageUrl;
    String? videoUrl;

    final ts = DateTime.now().millisecondsSinceEpoch;

    if (imageBytes != null && imageName != null) {
      try {
        imageUrl = await _dataProvider.uploadFile(
          'posts/images/${ts}_$imageName',
          imageBytes,
          'image/jpeg',
        );
      } catch (_) {
        // Storage not enabled — post will be created without the image
      }
    }

    if (videoBytes != null && videoName != null) {
      try {
        videoUrl = await _dataProvider.uploadFile(
          'posts/videos/${ts}_$videoName',
          videoBytes,
          'video/mp4',
        );
      } catch (_) {
        // Storage not enabled — post will be created without the video
      }
    }

    await _dataProvider.createPost({
      'title': title,
      'category': category,
      'body': body,
      'type': type,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'authorId': authorId,
      'authorName': authorName,
      'authorSpecialization': authorSpecialization,
      'createdAt': FieldValue.serverTimestamp(),
      'likeCount': 0,
    });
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
    final ts = DateTime.now().millisecondsSinceEpoch;

    if (newImageBytes != null && newImageName != null) {
      if (oldImageUrl != null) await _dataProvider.deleteFile(oldImageUrl);
      data['imageUrl'] = await _dataProvider.uploadFile(
        'posts/images/${ts}_$newImageName',
        newImageBytes,
        'image/jpeg',
      );
    }

    if (newVideoBytes != null && newVideoName != null) {
      if (oldVideoUrl != null) await _dataProvider.deleteFile(oldVideoUrl);
      data['videoUrl'] = await _dataProvider.uploadFile(
        'posts/videos/${ts}_$newVideoName',
        newVideoBytes,
        'video/mp4',
      );
    }

    await _dataProvider.updatePost(id, data);
  }

  Future<void> deletePost(String id, {String? imageUrl, String? videoUrl}) async {
    if (imageUrl != null) await _dataProvider.deleteFile(imageUrl);
    if (videoUrl != null) await _dataProvider.deleteFile(videoUrl);
    await _dataProvider.deletePost(id);
  }

  Future<void> likePost(String postId) => _dataProvider.likePost(postId);

  Future<List<Map<String, dynamic>>> getProviders() async {
    final docs = await _dataProvider.getProviders();
    return docs.map((d) => d.data()).toList();
  }
}
