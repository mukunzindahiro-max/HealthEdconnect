import 'package:cloud_firestore/cloud_firestore.dart';

class ContentModel {
  final String id;
  final String title;
  final String category;
  final String body;
  final String type;
  final String? imageUrl;
  final String? videoUrl;
  final String authorId;
  final String authorName;
  final String? authorSpecialization;
  final String? authorProfileImageUrl;
  final DateTime createdAt;
  final int likeCount;
  final List<String> likedBy;

  const ContentModel({
    required this.id,
    required this.title,
    required this.category,
    required this.body,
    required this.type,
    this.imageUrl,
    this.videoUrl,
    required this.authorId,
    required this.authorName,
    this.authorSpecialization,
    this.authorProfileImageUrl,
    required this.createdAt,
    this.likeCount = 0,
    this.likedBy = const [],
  });

  factory ContentModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data()!;
    return ContentModel(
      id: doc.id,
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      body: map['body'] ?? '',
      type: map['type'] ?? 'article',
      imageUrl: map['imageUrl'],
      videoUrl: map['videoUrl'],
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorSpecialization: map['authorSpecialization'],
      authorProfileImageUrl: map['authorProfileImageUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likeCount: map['likeCount'] ?? 0,
      likedBy: List<String>.from(map['likedBy'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'body': body,
      'type': type,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (videoUrl != null) 'videoUrl': videoUrl,
      'authorId': authorId,
      'authorName': authorName,
      if (authorSpecialization != null) 'authorSpecialization': authorSpecialization,
      if (authorProfileImageUrl != null) 'authorProfileImageUrl': authorProfileImageUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'likeCount': likeCount,
      'likedBy': likedBy,
    };
  }

  bool isLikedBy(String uid) => likedBy.contains(uid);

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 365) return '${diff.inDays ~/ 365}y ago';
    if (diff.inDays > 30) return '${diff.inDays ~/ 30}mo ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }

  String get likesFormatted {
    if (likeCount >= 1000) return '${(likeCount / 1000).toStringAsFixed(1)}k';
    return likeCount.toString();
  }
}
