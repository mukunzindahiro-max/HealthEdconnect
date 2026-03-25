import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../data_provider/auth_data_provider.dart';

class AuthRepository {
  final AuthDataProvider _dataProvider;

  AuthRepository({AuthDataProvider? dataProvider})
      : _dataProvider = dataProvider ?? AuthDataProvider();

  User? get currentUser => _dataProvider.currentUser;

  Stream<User?> get authStateChanges => _dataProvider.authStateChanges;

  bool get isEmailVerified => _dataProvider.isEmailVerified;

  Future<Map<String, dynamic>> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
    String? specialization,
  }) async {
    try {
      final credential = await _dataProvider.createUser(
        email: email.trim(),
        password: password,
      );

      await _dataProvider.updateDisplayName(name.trim());

      final userModel = UserModel(
        uid: credential.user!.uid,
        name: name.trim(),
        email: email.trim(),
        role: role,
        specialization: specialization,
      );

      final data = userModel.toMap();
      data['createdAt'] = FieldValue.serverTimestamp();
      await _dataProvider.storeUserData(credential.user!.uid, data);

      await _dataProvider.sendEmailVerification();

      return {'success': true};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getErrorMessage(e.code)};
    }
  }

  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _dataProvider.signIn(
        email: email.trim(),
        password: password,
      );

      if (!credential.user!.emailVerified) {
        return {'success': false, 'needsVerification': true};
      }

      final userModel = await getUserData(credential.user!.uid);
      return {
        'success': true,
        'role': userModel?.role ?? 'patient',
        'user': userModel,
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getErrorMessage(e.code)};
    }
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final credential = await _dataProvider.signInWithGoogle();
      if (credential == null) {
        return {'success': false, 'message': 'Google sign-in cancelled'};
      }

      final user = credential.user!;
      final existingUser = await getUserData(user.uid);

      if (existingUser == null) {
        final userModel = UserModel(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
          role: 'patient',
        );
        final data = userModel.toMap();
        data['createdAt'] = FieldValue.serverTimestamp();
        await _dataProvider.storeUserData(user.uid, data);
      } else if (existingUser.role == 'provider') {
        await _dataProvider.signOut();
        return {
          'success': false,
          'message': 'Google Sign-In is only available for patients. Please use email/password to log in as a Care Provider.',
        };
      }

      return {'success': true, 'role': 'patient'};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getErrorMessage(e.code)};
    } catch (e) {
      return {'success': false, 'message': 'Google sign-in failed. Please try again.'};
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    final doc = await _dataProvider.getUserDoc(uid);
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<String> getUserRole(String uid) async {
    final user = await getUserData(uid);
    return user?.role ?? 'patient';
  }

  Future<void> updateProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _dataProvider.updateUserData(uid, data);
    if (data.containsKey('name')) {
      await _dataProvider.updateDisplayName(data['name']);
    }
  }

  Future<void> deleteAccount() async {
    final uid = currentUser?.uid;
    if (uid != null) {
      await _dataProvider.deleteUserData(uid);
    }
    await _dataProvider.deleteAuthAccount();
  }

  Future<String> uploadProfileImage({
    required String uid,
    required Uint8List bytes,
  }) async {
    final dataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    await _dataProvider.updateUserData(uid, {'profileImageUrl': dataUri});
    return dataUri;
  }

  Future<void> sendEmailVerification() => _dataProvider.sendEmailVerification();

  Future<void> reloadUser() => _dataProvider.reloadUser();

  Future<Map<String, dynamic>> sendPasswordResetEmail(String email) async {
    try {
      await _dataProvider.sendPasswordResetEmail(email.trim());
      return {'success': true};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getErrorMessage(e.code)};
    }
  }

  Future<void> signOut() => _dataProvider.signOut();

  String _getErrorMessage(String code) {
    switch (code) {
      case 'weak-password':
        return 'The password is too weak.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'requires-recent-login':
        return 'Please log out and log back in before deleting your account.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
