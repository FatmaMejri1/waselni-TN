import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/features/favorites/data/favorite_service.dart';
import 'package:waselni/features/favorites/domain/favorite_type.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late FavoriteService favoriteService;

  const userId = 'user-123';

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    favoriteService = FavoriteService(firestore: fakeFirestore);
  });

  group('FavoriteService', () {
    test('adds and retrieves a line favorite', () async {
      await favoriteService.addFavorite(
        userId: userId,
        targetId: 'line-1',
        type: FavoriteType.line,
      );

      final isFav = await favoriteService.isFavorite(
        userId: userId,
        targetId: 'line-1',
        type: FavoriteType.line,
      );

      expect(isFav, isTrue);
    });

    test('removes a station favorite', () async {
      await favoriteService.addFavorite(
        userId: userId,
        targetId: 'station-1',
        type: FavoriteType.station,
      );

      await favoriteService.removeFavorite(
        userId: userId,
        targetId: 'station-1',
        type: FavoriteType.station,
      );

      final isFav = await favoriteService.isFavorite(
        userId: userId,
        targetId: 'station-1',
        type: FavoriteType.station,
      );

      expect(isFav, isFalse);
    });

    test('line and station with same ID do not collide', () async {
      await favoriteService.addFavorite(
        userId: userId,
        targetId: 'item-1',
        type: FavoriteType.line,
      );

      final isLineFav = await favoriteService.isFavorite(
        userId: userId,
        targetId: 'item-1',
        type: FavoriteType.line,
      );
      final isStationFav = await favoriteService.isFavorite(
        userId: userId,
        targetId: 'item-1',
        type: FavoriteType.station,
      );

      expect(isLineFav, isTrue);
      expect(isStationFav, isFalse);
    });

    test('watchFavorites streams the user favorites in real time', () async {
      final stream = favoriteService.watchFavorites(userId);

      await expectLater(stream, emits(isEmpty));

      await favoriteService.addFavorite(
        userId: userId,
        targetId: 'line-metro',
        type: FavoriteType.line,
      );

      await expectLater(stream, emits(hasLength(1)));
    });
  });
}
