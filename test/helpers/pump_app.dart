import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/misc.dart';
import 'package:mocktail/mocktail.dart';

import 'package:healthedconnectapp/data/repository/auth_repository.dart';
import 'package:healthedconnectapp/data/repository/content_repository.dart';
import 'package:healthedconnectapp/data/repository/notification_repository.dart';
import 'package:healthedconnectapp/models/comment_model.dart';
import 'package:healthedconnectapp/models/content_model.dart';
import 'package:healthedconnectapp/models/notification_model.dart';
import 'package:healthedconnectapp/models/user_model.dart';
import 'package:healthedconnectapp/providers/auth_provider.dart';
import 'package:healthedconnectapp/providers/content_provider.dart';
import 'package:healthedconnectapp/providers/notification_provider.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockContentRepository extends Mock implements ContentRepository {}

class MockNotificationRepository extends Mock
    implements NotificationRepository {}

class MockFirebaseUser extends Mock implements fb.User {}

class TestBookmarkNotifier extends BookmarkNotifier {
  final Set<String> _initial;
  TestBookmarkNotifier([this._initial = const {}]);

  @override
  Set<String> build() => Set.from(_initial);

  @override
  Future<void> toggle(String postId, {required String authorId}) async {
    final updated = Set<String>.from(state);
    if (updated.contains(postId)) {
      updated.remove(postId);
    } else {
      updated.add(postId);
    }
    state = updated;
  }
}

final testUser = UserModel(
  uid: 'test-uid',
  name: 'Test User',
  email: 'test@test.com',
  role: 'patient',
);

final testProviderUser = UserModel(
  uid: 'provider-uid',
  name: 'Dr. Test',
  email: 'dr@test.com',
  role: 'provider',
  specialization: 'Cardiology',
);

final testPost = ContentModel(
  id: 'post-1',
  title: 'Test Article',
  category: 'Health & Wellness',
  body: 'This is a test article body with enough content.',
  type: 'article',
  authorId: 'author-1',
  authorName: 'Dr. Author',
  authorSpecialization: 'Cardiology',
  createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  likeCount: 5,
  likedBy: ['user-x'],
);

final testVideoPost = ContentModel(
  id: 'post-2',
  title: 'Test Video',
  category: 'Fitness & Exercise',
  body: 'This is a test video body.',
  type: 'video',
  authorId: 'author-1',
  authorName: 'Dr. Author',
  createdAt: DateTime.now().subtract(const Duration(hours: 1)),
  likeCount: 3,
  likedBy: [],
);

final testInfographicPost = ContentModel(
  id: 'post-3',
  title: 'Test Infographic',
  category: 'Nutrition',
  body: 'This is a test infographic body.',
  type: 'infographic',
  authorId: 'author-1',
  authorName: 'Dr. Author',
  createdAt: DateTime.now().subtract(const Duration(hours: 3)),
  likeCount: 10,
  likedBy: [],
);

final testNotification = NotificationModel(
  id: 'notif-1',
  recipientId: 'test-uid',
  senderId: 'sender-1',
  senderName: 'Alice',
  postId: 'post-1',
  postTitle: 'Test Post',
  type: 'comment',
  message: 'commented on your post',
  createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
);

final testLikeNotification = NotificationModel(
  id: 'notif-2',
  recipientId: 'test-uid',
  senderId: 'sender-2',
  senderName: 'Bob',
  postId: 'post-1',
  postTitle: 'Test Post',
  type: 'like',
  message: 'liked your post',
  createdAt: DateTime.now().subtract(const Duration(hours: 1)),
);

final testNewContentNotification = NotificationModel(
  id: 'notif-3',
  recipientId: 'test-uid',
  senderId: 'sender-3',
  senderName: 'Dr. Charlie',
  postId: 'post-2',
  postTitle: 'New Article',
  type: 'new_content',
  message: 'published new content',
  createdAt: DateTime.now().subtract(const Duration(days: 1)),
);

List<Override> buildOverrides({
  MockAuthRepository? authRepo,
  MockContentRepository? contentRepo,
  MockNotificationRepository? notifRepo,
  UserModel? user,
  List<ContentModel>? posts,
  List<NotificationModel>? notifications,
  List<CommentModel>? comments,
  int unread = 0,
  Set<String> bookmarkIds = const {},
  fb.User? firebaseUser,
}) {
  return [
    authRepositoryProvider.overrideWithValue(authRepo ?? MockAuthRepository()),
    contentRepositoryProvider
        .overrideWithValue(contentRepo ?? MockContentRepository()),
    notificationRepositoryProvider
        .overrideWithValue(notifRepo ?? MockNotificationRepository()),
    currentUserDataProvider.overrideWith((ref) async => user ?? testUser),
    authStateProvider.overrideWith((ref) =>
        firebaseUser != null ? Stream.value(firebaseUser) : const Stream.empty()),
    postsStreamProvider
        .overrideWith((ref) => Stream.value(posts ?? [testPost])),
    providersListProvider.overrideWith((ref) async => []),
    notificationsStreamProvider
        .overrideWith((ref) => Stream.value(notifications ?? [])),
    unreadCountProvider.overrideWithValue(unread),
    bookmarkIdsProvider.overrideWith(() => TestBookmarkNotifier(bookmarkIds)),
    commentsStreamProvider
        .overrideWith((ref, postId) => Stream.value(comments ?? [])),
    postsByAuthorProvider
        .overrideWith((ref, authorId) => Stream.value(posts ?? [testPost])),
  ];
}

extension PumpApp on WidgetTester {
  Future<void> pumpScreen(
    Widget widget, {
    List<Override> overrides = const [],
  }) async {
    await pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(home: widget),
      ),
    );
    await pump();
  }
}
