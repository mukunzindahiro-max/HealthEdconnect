import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/content_model.dart';
import '../../providers/content_provider.dart';
import 'home_screen.dart';

const _blue = Color(0xFF4A6CF7);

class BookmarkScreen extends ConsumerStatefulWidget {
  const BookmarkScreen({super.key});

  @override
  ConsumerState<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends ConsumerState<BookmarkScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<ContentModel> _filterByType(List<ContentModel> posts, String type) {
    return posts.where((p) => p.type == type).toList();
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(postsStreamProvider);
    final bookmarkIds = ref.watch(bookmarkIdsProvider);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                const Text('HealthConnect',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(30),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: _blue,
                borderRadius: BorderRadius.circular(30),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              dividerHeight: 0,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [
                Tab(text: 'Article'),
                Tab(text: 'Video'),
                Tab(text: 'Infographics'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: postsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: _blue)),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (allPosts) {
                final bookmarkedPosts = allPosts
                    .where((p) => bookmarkIds.contains(p.id))
                    .toList();

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _BookmarkList(posts: _filterByType(bookmarkedPosts, 'article')),
                    _BookmarkList(posts: _filterByType(bookmarkedPosts, 'video')),
                    _BookmarkList(posts: _filterByType(bookmarkedPosts, 'infographic')),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BookmarkList extends StatelessWidget {
  final List<ContentModel> posts;
  const _BookmarkList({required this.posts});

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('No bookmarks yet',
                style: TextStyle(fontSize: 15, color: Colors.grey.shade500)),
            const SizedBox(height: 6),
            Text('Save articles, videos, or infographics to view them here',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: posts.length,
      itemBuilder: (_, i) => ContentCard(post: posts[i]),
    );
  }
}
