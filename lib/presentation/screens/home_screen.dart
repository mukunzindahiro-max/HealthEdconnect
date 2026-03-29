import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/content_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/content_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/image_utils.dart';
import 'bookmark_screen.dart';
import 'content_creation_screen.dart';
import 'content_detail_screen.dart';
import 'my_profile_screen.dart';
import 'notification_screen.dart';

const _blue = Color(0xFF4A6CF7);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserDataProvider);
    final userData = userAsync.when(
      data: (user) => user,
      loading: () => null,
      error: (_, _) => null,
    );

    final isProvider = userData?.isProvider ?? false;

    final List<Widget> pages;
    if (isProvider) {
      pages = [
        _HomeFeedPage(
            userName: userData?.name,
            profileImageUrl: userData?.profileImageUrl),
        const _SearchPage(),
        ContentCreationScreen(
          authorId: userData!.uid,
          authorName: userData.name,
          authorSpecialization: userData.specialization,
          authorProfileImageUrl: userData.profileImageUrl,
        ),
        const BookmarkScreen(),
        MyProfileScreen(
          name: userData.name,
          role: userData.role,
          specialization: userData.specialization,
          profileImageUrl: userData.profileImageUrl,
        ),
      ];
    } else {
      pages = [
        _HomeFeedPage(
            userName: userData?.name,
            profileImageUrl: userData?.profileImageUrl),
        const _SearchPage(),
        const BookmarkScreen(),
        MyProfileScreen(
          name: userData?.name,
          role: userData?.role,
          specialization: userData?.specialization,
          profileImageUrl: userData?.profileImageUrl,
        ),
      ];
    }

    if (_currentIndex >= pages.length) {
      _currentIndex = 0;
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: isProvider
                  ? [
                      _buildNavItem(Icons.home_outlined, Icons.home, 0),
                      _buildNavItem(Icons.search_outlined, Icons.search, 1),
                      _buildAddButton(),
                      _buildNavItem(Icons.bookmark_outline, Icons.bookmark, 3),
                      _buildNavItem(Icons.person_outline, Icons.person, 4),
                    ]
                  : [
                      _buildNavItem(Icons.home_outlined, Icons.home, 0),
                      _buildNavItem(Icons.search_outlined, Icons.search, 1),
                      _buildNavItem(Icons.bookmark_outline, Icons.bookmark, 2),
                      _buildNavItem(Icons.person_outline, Icons.person, 3),
                    ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, IconData activeIcon, int index) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Icon(
        isActive ? activeIcon : icon,
        size: 28,
        color: isActive ? _blue : Colors.grey.shade400,
      ),
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 2),
      child: Container(
        width: 42,
        height: 42,
        decoration: const BoxDecoration(color: _blue, shape: BoxShape.circle),
        child: const Icon(Icons.add, color: Colors.white, size: 26),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home Feed Page
// ---------------------------------------------------------------------------
class _HomeFeedPage extends ConsumerStatefulWidget {
  final String? userName;
  final String? profileImageUrl;
  const _HomeFeedPage({this.userName, this.profileImageUrl});

  @override
  ConsumerState<_HomeFeedPage> createState() => _HomeFeedPageState();
}

class _HomeFeedPageState extends ConsumerState<_HomeFeedPage> {
  int _feedTab = 0;
  final _feedTabs = ['Trending', 'Recommended', 'Latest'];
  final _searchController = TextEditingController();
  String _searchQuery = '';
  List<ContentModel>? _cachedRecommended;
  int _lastRecommendedCount = -1;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ContentModel> _sortPosts(List<ContentModel> posts) {
    final sorted = List<ContentModel>.from(posts);
    switch (_feedTab) {
      case 0:
        final authorPostCounts = <String, int>{};
        for (final p in posts) {
          authorPostCounts[p.authorId] =
              (authorPostCounts[p.authorId] ?? 0) + 1;
        }
        sorted.sort((a, b) {
          final aScore =
              a.likeCount + (authorPostCounts[a.authorId] ?? 0) * 3;
          final bScore =
              b.likeCount + (authorPostCounts[b.authorId] ?? 0) * 3;
          return bScore.compareTo(aScore);
        });
        break;
      case 1:
        if (_cachedRecommended == null ||
            _lastRecommendedCount != posts.length) {
          _cachedRecommended = List<ContentModel>.from(posts)..shuffle();
          _lastRecommendedCount = posts.length;
        }
        return _applySearch(_cachedRecommended!);
      case 2:
      default:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return _applySearch(sorted);
  }

  List<ContentModel> _applySearch(List<ContentModel> posts) {
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      return posts
          .where((p) =>
              p.title.toLowerCase().contains(q) ||
              p.body.toLowerCase().contains(q) ||
              p.authorName.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q))
          .toList();
    }
    return posts;
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(postsStreamProvider);
    final providersAsync = ref.watch(providersListProvider);

    return SafeArea(
      child: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: postsAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: _blue)),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (posts) {
                final sorted = _sortPosts(posts);
                return ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    providersAsync.when(
                      data: (providers) => providers.isEmpty
                          ? const SizedBox.shrink()
                          : _buildProviderCards(providers),
                      loading: () => const SizedBox(height: 120),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 8),
                    _buildFilterRow(),
                    const SizedBox(height: 8),
                    if (sorted.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 60),
                        child: Center(
                          child: Text('No content yet',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 16)),
                        ),
                      )
                    else
                      ...sorted.map((post) => ContentCard(post: post)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'HealthConnect',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              _HeaderNotificationButton(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NotificationScreen()),
                  );
                },
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.grey.shade200,
                backgroundImage:
                    imageProviderFromUrl(widget.profileImageUrl),
                child: widget.profileImageUrl == null
                    ? const Icon(Icons.person, color: Colors.grey, size: 22)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('explore',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle:
                    TextStyle(color: Colors.grey.shade400, fontSize: 14),
                prefixIcon:
                    Icon(Icons.search, color: Colors.grey.shade400),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildFeedTabs(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildFeedTabs() {
    return Row(
      children: List.generate(_feedTabs.length, (i) {
        final active = _feedTab == i;
        return Padding(
          padding: const EdgeInsets.only(right: 20),
          child: GestureDetector(
            onTap: () => setState(() => _feedTab = i),
            child: Column(
              children: [
                Text(
                  _feedTabs[i],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? _blue : Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 2,
                  width: 50,
                  color: active ? _blue : Colors.transparent,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildProviderCards(List<Map<String, dynamic>> providers) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: providers.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final p = providers[index];
          final profileImg = p['profileImageUrl'] as String?;
          return SizedBox(
            width: 110,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: imageProviderFromUrl(profileImg),
                  child: profileImg == null
                      ? const Icon(Icons.person,
                          size: 40, color: Colors.grey)
                      : null,
                ),
                const SizedBox(height: 8),
                Text(
                  'Dr. ${p['name'] ?? 'Doctor'}',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
                if (p['specialization'] != null)
                  Text(
                    p['specialization'],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 10, color: Colors.grey.shade500),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text('Articles',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 10),
          const Spacer(),
          Icon(Icons.bookmark_border,
              color: Colors.grey.shade500, size: 22),
          const SizedBox(width: 12),
          Icon(Icons.tune, color: Colors.grey.shade500, size: 22),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search Page
// ---------------------------------------------------------------------------
class _SearchPage extends ConsumerStatefulWidget {
  const _SearchPage();

  @override
  ConsumerState<_SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<_SearchPage> {
  final _controller = TextEditingController();
  String _query = '';
  int _tab = 0;
  String? _selectedCategory;
  final _tabs = ['All', 'Category', 'Popular', 'Recents'];

  static const _categories = [
    'Health & Wellness',
    'Nutrition',
    'Mental Health',
    'Fitness & Exercise',
    'Chronic Disease',
    'Preventive Care',
    'Women\'s Health',
    'Children\'s Health',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<ContentModel> _filter(List<ContentModel> posts) {
    var filtered = List<ContentModel>.from(posts);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      filtered = filtered
          .where((p) =>
              p.title.toLowerCase().contains(q) ||
              p.body.toLowerCase().contains(q) ||
              p.authorName.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q))
          .toList();
    }
    switch (_tab) {
      case 1:
        if (_selectedCategory != null) {
          filtered = filtered
              .where((p) => p.category == _selectedCategory)
              .toList();
        }
        break;
      case 2:
        filtered.sort((a, b) => b.likeCount.compareTo(a.likeCount));
        break;
      case 3:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(postsStreamProvider);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                const Row(
                  children: [
                    Text('HealthConnect',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _controller,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search',
                      hintStyle: TextStyle(
                          color: Colors.grey.shade400, fontSize: 14),
                      prefixIcon:
                          Icon(Icons.search, color: Colors.grey.shade400),
                      border: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _buildTabs(),
                if (_tab == 1) ...[
                  const SizedBox(height: 10),
                  _buildCategoryChips(),
                ],
                const SizedBox(height: 10),
              ],
            ),
          ),
          Expanded(
            child: postsAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: _blue)),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (posts) {
                final filtered = _filter(posts);
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                        _query.isEmpty
                            ? 'Search for health content'
                            : 'No results found',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 15)),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 0, vertical: 4),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) =>
                      ContentCard(post: filtered[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          if (i == 0) {
            final active = _selectedCategory == null;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = null),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? _blue : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    'All',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            );
          }
          final cat = _categories[i - 1];
          final active = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active ? _blue : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabs() {
    return Row(
      children: List.generate(_tabs.length, (i) {
        final active = _tab == i;
        return Padding(
          padding: const EdgeInsets.only(right: 18),
          child: GestureDetector(
            onTap: () => setState(() => _tab = i),
            child: Column(
              children: [
                Text(
                  _tabs[i],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? _blue : Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 2,
                  width: 40,
                  color: active ? _blue : Colors.transparent,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared Content Card Widget
// ---------------------------------------------------------------------------
class ContentCard extends ConsumerWidget {
  final ContentModel post;
  const ContentCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarkIdsProvider);
    final isBookmarked = bookmarks.contains(post.id);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, animation, secondaryAnimation) => FadeTransition(
              opacity: animation,
              child: ContentDetailScreen(post: post),
            ),
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        elevation: 1,
        shadowColor: Colors.grey.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Theme.of(context).dividerColor),
        ),
        child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'post_image_${post.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: post.imageUrl != null
                    ? buildImageFromUrl(
                        post.imageUrl!,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _placeholderThumb(),
                      )
                    : _placeholderThumb(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          post.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => ref
                            .read(bookmarkIdsProvider.notifier)
                            .toggle(post.id, authorId: post.authorId),
                        child: Icon(
                          isBookmarked
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: isBookmarked
                              ? _blue
                              : Colors.grey.shade400,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    post.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: Colors.grey.shade300,
                        backgroundImage: imageProviderFromUrl(
                            post.authorProfileImageUrl),
                        child: post.authorProfileImageUrl == null
                            ? const Icon(Icons.person,
                                size: 12, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          post.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600),
                        ),
                      ),
                      Text(post.timeAgo,
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade400)),
                      const SizedBox(width: 10),
                      Icon(Icons.favorite,
                          size: 14, color: Colors.red.shade300),
                      const SizedBox(width: 3),
                      Text(post.likesFormatted,
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _placeholderThumb() {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: const Color(0xFFE8ECF4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        post.type == 'video'
            ? Icons.play_circle_outline
            : post.type == 'infographic'
                ? Icons.image_outlined
                : Icons.article_outlined,
        size: 36,
        color: _blue.withValues(alpha: 0.5),
      ),
    );
  }
}

class _HeaderNotificationButton extends ConsumerWidget {
  const _HeaderNotificationButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF4A8AF5),
            ),
          ),
          if (unread > 0)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  unread > 9 ? '9+' : '$unread',
                  style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
