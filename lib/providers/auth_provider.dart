import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repository/auth_repository.dart';
import '../models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StreamProvider<User?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges;
});

final userDataProvider = FutureProvider.family<UserModel?, String>((ref, uid) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.getUserData(uid);
});

final currentUserDataProvider = FutureProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user != null) {
        final repo = ref.watch(authRepositoryProvider);
        return repo.getUserData(user.uid);
      }
      return null;
    },
    loading: () => null,
    error: (_, _) => null,
  );
});
