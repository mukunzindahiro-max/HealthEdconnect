import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repository/notification_repository.dart';
import '../models/notification_model.dart';
import 'auth_provider.dart';

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepository());

final notificationsStreamProvider =
    StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();
  final repo = ref.watch(notificationRepositoryProvider);
  return repo.notificationsStream(user.uid);
});

final unreadCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsStreamProvider).value ?? [];
  return notifications.where((n) => !n.read).length;
});
