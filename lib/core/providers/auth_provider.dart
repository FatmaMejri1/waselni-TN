import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/auth_service.dart';
import '../../features/auth/domain/user_model.dart';
import '../constants/firestore_paths.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges.asyncMap((user) async {
    if (user != null) {
      await authService.ensureUserProfile(user);
    }
    return user;
  });
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final userProfileProvider = StreamProvider.family<UserModel?, String>((
  ref,
  userId,
) {
  return ref
      .watch(firestoreProvider)
      .collection(FirestorePaths.users)
      .doc(userId)
      .snapshots()
      .map((snapshot) {
        if (!snapshot.exists) {
          return null;
        }

        final data = snapshot.data();

        if (data == null) {
          return null;
        }

        return UserModel.fromMap(data, documentId: snapshot.id);
      });
});

final currentUserProvider = Provider<AsyncValue<UserModel?>>((ref) {
  final authState = ref.watch(authStateProvider);

  return authState.when(
    data: (firebaseUser) {
      if (firebaseUser == null) {
        return const AsyncData<UserModel?>(null);
      }

      return ref.watch(userProfileProvider(firebaseUser.uid));
    },
    loading: () => const AsyncLoading<UserModel?>(),
    error: (error, stackTrace) {
      return AsyncError<UserModel?>(error, stackTrace);
    },
  );
});

final userRoleProvider = Provider<AsyncValue<UserRole?>>((ref) {
  return ref
      .watch(currentUserProvider)
      .whenData((userProfile) => userProfile?.role);
});
