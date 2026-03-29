import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/comment_model.dart';
import '../../models/content_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/content_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/image_utils.dart';

const _blue = Color(0xFF4A6CF7);

class ContentDetailScreen extends ConsumerStatefulWidget {
  final ContentModel post;

  const ContentDetailScreen({super.key, required this.post});

  @override
  ConsumerState<ContentDetailScreen> createState() =>
      _ContentDetailScreenState();
}

class _ContentDetailScreenState extends ConsumerState<ContentDetailScreen> {
  final _commentController = TextEditingController();
  bool _sendingComment = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _toggleLike() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final userData = ref.read(currentUserDataProvider).value;

    final postsAsync = ref.read(postsStreamProvider);
    ContentModel? livePost;
    postsAsync.whenData((posts) {
      try {
        livePost = posts.firstWhere((p) => p.id == widget.post.id);
      } catch (_) {}
    });
    final post = livePost ?? widget.post;
    final wasLiked = post.isLikedBy(user.uid);

    final repo = ref.read(contentRepositoryProvider);
    await repo.toggleLike(widget.post.id, user.uid);

    if (!wasLiked) {
      final notifRepo = ref.read(notificationRepositoryProvider);
      notifRepo.sendLikeNotification(
        recipientId: widget.post.authorId,
        senderId: user.uid,
        senderName: userData?.name ?? user.displayName ?? 'User',
        senderProfileImageUrl: userData?.profileImageUrl,
        postId: widget.post.id,
        postTitle: widget.post.title,
      );
    }
  }

  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final userData = ref.read(currentUserDataProvider).value;

    setState(() => _sendingComment = true);

    try {
      final senderName = userData?.name ?? user.displayName ?? 'User';
      final repo = ref.read(contentRepositoryProvider);
      await repo.addComment(
        postId: widget.post.id,
        authorId: user.uid,
        authorName: senderName,
        authorProfileImageUrl: userData?.profileImageUrl,
        text: text,
      );

      final notifRepo = ref.read(notificationRepositoryProvider);
      notifRepo.sendCommentNotification(
        recipientId: widget.post.authorId,
        senderId: user.uid,
        senderName: senderName,
        senderProfileImageUrl: userData?.profileImageUrl,
        postId: widget.post.id,
        postTitle: widget.post.title,
      );

      _commentController.clear();
      if (!mounted) return;
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post comment: $e')),
      );
    } finally {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  Future<void> _deleteComment(CommentModel comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text('Are you sure you want to delete this comment?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final repo = ref.read(contentRepositoryProvider);
    await repo.deleteComment(widget.post.id, comment.id);
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(postsStreamProvider);
    final currentUser = ref.watch(authStateProvider).value;
    final uid = currentUser?.uid ?? '';

    final livePost = postsAsync.whenData((posts) {
      try {
        return posts.firstWhere((p) => p.id == widget.post.id);
      } catch (_) {
        return widget.post;
      }
    });

    final post = livePost.value ?? widget.post;
    final isLiked = post.isLikedBy(uid);

    final commentsAsync = ref.watch(commentsStreamProvider(widget.post.id));

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth > 700 ? 640.0 : double.infinity;
            return Column(
              children: [
                _buildHeader(context, post),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxW),
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          if (post.imageUrl != null) _buildImage(post),
                          _buildContent(post, isLiked),
                          const Divider(height: 1),
                          _buildCommentsSection(commentsAsync, uid),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildCommentInput(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ContentModel post) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new,
                color: _blue, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              post.type == 'video'
                  ? 'Video'
                  : post.type == 'infographic'
                      ? 'Infographic'
                      : 'Article',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _blue),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildImage(ContentModel post) {
    return Hero(
      tag: 'post_image_${post.id}',
      child: ClipRRect(
        child: buildImageFromUrl(
          post.imageUrl!,
          width: double.infinity,
          height: 220,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildContent(ContentModel post, bool isLiked) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              post.category,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _blue),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            post.title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey.shade200,
                backgroundImage:
                    imageProviderFromUrl(post.authorProfileImageUrl),
                child: post.authorProfileImageUrl == null
                    ? const Icon(Icons.person, size: 20, color: Colors.grey)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    if (post.authorSpecialization != null)
                      Text(
                        post.authorSpecialization!,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                      ),
                  ],
                ),
              ),
              Text(post.timeAgo,
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey.shade400)),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            post.body,
            style: TextStyle(
              fontSize: 15,
              height: 1.7,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              GestureDetector(
                onTap: _toggleLike,
                child: Row(
                  children: [
                    Icon(
                      isLiked ? Icons.favorite : Icons.favorite_border,
                      color: isLiked ? Colors.red : Colors.grey.shade400,
                      size: 26,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      post.likesFormatted,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Icon(Icons.chat_bubble_outline,
                  color: Colors.grey.shade400, size: 24),
              const SizedBox(width: 6),
              Consumer(builder: (context, ref, _) {
                final comments =
                    ref.watch(commentsStreamProvider(widget.post.id));
                final count = comments.value?.length ?? 0;
                return Text(
                  count.toString(),
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600),
                );
              }),
              const Spacer(),
              GestureDetector(
                onTap: () => ref
                    .read(bookmarkIdsProvider.notifier)
                    .toggle(widget.post.id, authorId: widget.post.authorId),
                child: Consumer(builder: (context, ref, _) {
                  final bookmarks = ref.watch(bookmarkIdsProvider);
                  final isBookmarked = bookmarks.contains(widget.post.id);
                  return Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: isBookmarked ? _blue : Colors.grey.shade400,
                    size: 26,
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsSection(
      AsyncValue<List<CommentModel>> commentsAsync, String currentUid) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Comments',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface),
          ),
          const SizedBox(height: 12),
          commentsAsync.when(
            loading: () => const Center(
                child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: _blue),
            )),
            error: (e, _) => Text('Error loading comments: $e'),
            data: (comments) {
              if (comments.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'No comments yet. Be the first!',
                      style: TextStyle(
                          fontSize: 14, color: Colors.grey.shade400),
                    ),
                  ),
                );
              }
              return Column(
                children: comments
                    .map((c) => _buildCommentTile(c, currentUid))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCommentTile(CommentModel comment, String currentUid) {
    final isOwn = comment.authorId == currentUid;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.grey.shade200,
            backgroundImage:
                imageProviderFromUrl(comment.authorProfileImageUrl),
            child: comment.authorProfileImageUrl == null
                ? const Icon(Icons.person, size: 16, color: Colors.grey)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.authorName,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.timeAgo,
                      style: TextStyle(
                          fontSize: 11, color: Colors.grey.shade400),
                    ),
                    const Spacer(),
                    if (isOwn)
                      GestureDetector(
                        onTap: () => _deleteComment(comment),
                        child: Icon(Icons.delete_outline,
                            size: 16, color: Colors.grey.shade400),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Write a comment...',
                  hintStyle:
                      TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _sendingComment ? null : _addComment,
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                    color: _blue, shape: BoxShape.circle),
                child: _sendingComment
                    ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded,
                        color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
