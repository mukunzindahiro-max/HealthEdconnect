import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/repository/content_repository.dart';
import '../models/comment_model.dart';
import '../models/content_model.dart';
import 'auth_provider.dart';

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository();
});

final postsStreamProvider = StreamProvider<List<ContentModel>>((ref) {
  final repo = ref.watch(contentRepositoryProvider);
  return repo.postsStream();
});

final postsByTypeProvider =
    StreamProvider.family<List<ContentModel>, String>((ref, type) {
  final repo = ref.watch(contentRepositoryProvider);
  return repo.postsByTypeStream(type);
});

final postsByAuthorProvider =
    StreamProvider.family<List<ContentModel>, String>((ref, authorId) {
  final repo = ref.watch(contentRepositoryProvider);
  return repo.postsByAuthorStream(authorId);
});

final commentsStreamProvider =
    StreamProvider.family<List<CommentModel>, String>((ref, postId) {
  final repo = ref.watch(contentRepositoryProvider);
  return repo.commentsStream(postId);
});

final providersListProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) {
  final repo = ref.watch(contentRepositoryProvider);
  return repo.getProviders();
});

final bookmarkIdsProvider =
    NotifierProvider<BookmarkNotifier, Set<String>>(BookmarkNotifier.new);

class BookmarkNotifier extends Notifier<Set<String>> {
  static final _bookmarksCol =
      FirebaseFirestore.instance.collection('bookmarks');

  @override
  Set<String> build() {
    final authState = ref.watch(authStateProvider);
    final uid = authState.value?.uid;
    if (uid != null) {
      _load(uid);
    }
    return {};
  }

  String? get _currentUid => ref.read(authStateProvider).value?.uid;

  String _key(String uid) => 'bookmarked_posts_$uid';

  Future<void> _load(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key(uid)) ?? [];
    state = list.toSet();
    _syncToFirestore(uid, list);
  }

  Future<void> _syncToFirestore(String uid, List<String> postIds) async {
    if (postIds.isEmpty) return;
    final existing = await _bookmarksCol.where('userId', isEqualTo: uid).get();
    final existingPostIds =
        existing.docs.map((d) => d.data()['postId'] as String).toSet();

    final postsCol = FirebaseFirestore.instance.collection('posts');
    for (final postId in postIds) {
      if (existingPostIds.contains(postId)) continue;
      final postDoc = await postsCol.doc(postId).get();
      if (postDoc.exists) {
        _addFirestoreBookmark(uid, postId, postDoc.data()?['authorId'] ?? '');
      }
    }
  }

  Future<void> toggle(String postId, {required String authorId}) async {
    final uid = _currentUid;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    final updated = Set<String>.from(state);
    if (updated.contains(postId)) {
      updated.remove(postId);
      _removeFirestoreBookmark(uid, postId);
    } else {
      updated.add(postId);
      _addFirestoreBookmark(uid, postId, authorId);
    }
    await prefs.setStringList(_key(uid), updated.toList());
    state = updated;
  }

  void _addFirestoreBookmark(
      String userId, String postId, String authorId) {
    _bookmarksCol.doc('${userId}_$postId').set({
      'userId': userId,
      'postId': postId,
      'authorId': authorId,
    });
  }

  void _removeFirestoreBookmark(String userId, String postId) {
    _bookmarksCol.doc('${userId}_$postId').delete();
  }

  bool isBookmarked(String postId) => state.contains(postId);
}
