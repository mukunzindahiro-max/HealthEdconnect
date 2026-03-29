import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/content_model.dart';
import '../../models/notification_model.dart';
import '../../providers/content_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/image_utils.dart';
import 'content_detail_screen.dart';

const _blue = Color(0xFF3568FF);

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsStreamProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, ref),
            Expanded(
              child: notificationsAsync.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(color: _blue)),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (notifications) {
                  if (notifications.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.notifications_none_rounded,
                              size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            'No notifications yet',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade400),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'You\'ll get notified when someone\ninteracts with your posts',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey.shade400),
                          ),
                        ],
                      ),
                    );
                  }

                  final grouped = _groupByDate(notifications);

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: grouped.length,
                    itemBuilder: (context, index) {
                      final section = grouped[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (index == 0) const SizedBox(height: 4),
                          _SectionChip(label: section.label),
                          const SizedBox(height: 14),
                          for (final notif in section.items)
                            _NotificationTile(notification: notif),
                          const SizedBox(height: 6),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.pop(context),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.arrow_back_ios_new, color: _blue, size: 18),
            ),
          ),
          const Expanded(
            child: Text(
              'Notifications',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _blue,
              ),
            ),
          ),
          if (unread > 0)
            GestureDetector(
              onTap: () {
                final repo = ref.read(notificationRepositoryProvider);
                final notifs =
                    ref.read(notificationsStreamProvider).value ?? [];
                if (notifs.isNotEmpty) {
                  repo.markAllAsRead(notifs.first.recipientId);
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: _blue.withValues(alpha: 0.10),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Mark all',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _blue,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _blue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$unread',
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  List<_DateSection> _groupByDate(List<NotificationModel> notifications) {
    final Map<String, List<NotificationModel>> map = {};
    for (final n in notifications) {
      final label = n.dateLabel;
      map.putIfAbsent(label, () => []).add(n);
    }
    return map.entries
        .map((e) => _DateSection(label: e.key, items: e.value))
        .toList();
  }
}

class _DateSection {
  final String label;
  final List<NotificationModel> items;
  const _DateSection({required this.label, required this.items});
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: _blue,
        ),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  final NotificationModel notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isComment = notification.type == 'comment';
    final isNewContent = notification.type == 'new_content';

    return GestureDetector(
      onTap: () => _navigateToPost(context, ref),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notification.read
              ? Theme.of(context).colorScheme.surface
              : _blue.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: notification.read
              ? null
              : Border.all(color: _blue.withValues(alpha: 0.12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 21,
              backgroundColor: Colors.grey.shade200,
              backgroundImage:
                  imageProviderFromUrl(notification.senderProfileImageUrl),
              child: notification.senderProfileImageUrl == null
                  ? const Icon(Icons.person, size: 20, color: Colors.grey)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                          fontSize: 14, color: Theme.of(context).colorScheme.onSurface),
                      children: [
                        TextSpan(
                          text: notification.senderName,
                          style:
                              const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: ' ${notification.message}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.postTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  notification.timeAgo,
                  style: TextStyle(
                      fontSize: 11, color: Colors.grey.shade400),
                ),
                const SizedBox(height: 6),
                Icon(
                  isComment
                      ? Icons.chat_bubble_outline
                      : isNewContent
                          ? Icons.article_outlined
                          : Icons.favorite_border,
                  size: 18,
                  color: isComment || isNewContent
                      ? _blue
                      : Colors.red.shade300,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToPost(BuildContext context, WidgetRef ref) async {
    if (!notification.read) {
      final repo = ref.read(notificationRepositoryProvider);
      repo.markAsRead(notification.id);
    }

    final posts = ref.read(postsStreamProvider).value ?? [];
    ContentModel? post;
    try {
      post = posts.firstWhere((p) => p.id == notification.postId);
    } catch (_) {}

    if (post != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ContentDetailScreen(post: post!)),
      );
    }
  }
}
