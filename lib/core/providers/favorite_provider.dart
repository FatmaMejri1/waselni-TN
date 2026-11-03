import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/favorites/data/favorite_service.dart';
import '../../features/favorites/domain/favorite_model.dart';
import 'auth_provider.dart';

final favoriteServiceProvider = Provider<FavoriteService>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return FavoriteService(firestore: firestore);
});

final userFavoritesProvider = StreamProvider<List<FavoriteModel>>((ref) {
  final authState = ref.watch(authStateProvider);

  return authState.when(
    data: (user) {
      if (user == null) {
        return Stream.value(const <FavoriteModel>[]);
      }

      final favoriteService = ref.watch(favoriteServiceProvider);
      return favoriteService.watchFavorites(user.uid);
    },
    loading: () => const Stream<List<FavoriteModel>>.empty(),
    error: (error, stackTrace) =>
        Stream<List<FavoriteModel>>.error(error, stackTrace),
  );
});
