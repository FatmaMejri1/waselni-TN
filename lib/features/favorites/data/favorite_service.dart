import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/firestore_paths.dart';
import '../domain/favorite_model.dart';
import '../domain/favorite_type.dart';

class FavoriteService {
  FavoriteService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _userFavorites(String userId) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(userId)
        .collection(FirestorePaths.favorites);
  }

  /// Composite ID prevents collisions between lines and stations with same ID.
  String _favoriteId(FavoriteType type, String targetId) =>
      '${type.name}_$targetId';

  Stream<List<FavoriteModel>> watchFavorites(String userId) {
    return _userFavorites(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FavoriteModel.fromMap(doc.data()))
              .toList(),
        );
  }

  Future<void> addFavorite({
    required String userId,
    required String targetId,
    required FavoriteType type,
  }) {
    final docId = _favoriteId(type, targetId);
    final favorite = FavoriteModel(
      id: docId,
      targetId: targetId,
      type: type,
      createdAt: DateTime.now(),
    );

    return _userFavorites(userId).doc(docId).set(favorite.toMap());
  }

  Future<void> removeFavorite({
    required String userId,
    required String targetId,
    required FavoriteType type,
  }) {
    final docId = _favoriteId(type, targetId);
    return _userFavorites(userId).doc(docId).delete();
  }

  Future<bool> isFavorite({
    required String userId,
    required String targetId,
    required FavoriteType type,
  }) async {
    final docId = _favoriteId(type, targetId);
    final doc = await _userFavorites(userId).doc(docId).get();
    return doc.exists;
  }
}
