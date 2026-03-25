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
  }

  Future<void> toggle(String postId) async {
    final uid = _currentUid;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    final updated = Set<String>.from(state);
    if (updated.contains(postId)) {
      updated.remove(postId);
    } else {
      updated.add(postId);
    }
    await prefs.setStringList(_key(uid), updated.toList());
    state = updated;
  }

  bool isBookmarked(String postId) => state.contains(postId);
}
