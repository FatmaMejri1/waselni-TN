import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waselni/core/constants/firestore_paths.dart';
import 'package:waselni/core/providers/auth_provider.dart';
import 'package:waselni/core/providers/live_tracking_provider.dart';
import 'package:waselni/core/router/app_router.dart';
import 'package:waselni/features/auth/data/auth_service.dart';
import 'package:waselni/features/favorites/domain/favorite_type.dart';
import 'package:waselni/features/favorites/presentation/favorites_screen.dart';
import 'package:waselni/features/live_tracking/domain/vehicle_model.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/station_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';
import 'package:waselni/features/transport/presentation/line_details_screen.dart';
import 'package:waselni/l10n/app_localizations.dart';

class MockAuthService extends Mock implements AuthService {}

class MockUser extends Mock implements User {}

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockAuthService mockAuthService;
  late MockUser mockUser;

  const userId = 'user-test';
  final now = DateTime(2026, 10, 31);

  final testLine = LineModel(
    id: 'fav-line-1',
    name: 'Metro 2 Ariana',
    code: 'M2',
    transportType: TransportType.metro,
    createdAt: now,
    updatedAt: now,
  );

  final testStation = StationModel(
    id: 'fav-station-1',
    name: 'Station Ariana',
    latitude: 36.8665,
    longitude: 10.1915,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuthService = MockAuthService();
    mockUser = MockUser();

    when(() => mockUser.uid).thenReturn(userId);
  });

  void mockAuthenticatedUser() {
    when(() => mockAuthService.currentUser).thenReturn(mockUser);

    when(
      () => mockAuthService.authStateChanges,
    ).thenAnswer((_) => Stream.value(mockUser));

    when(
      () => mockAuthService.ensureUserProfile(mockUser),
    ).thenAnswer((_) async {});
  }

  Future<void> pumpFavoritesScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firestoreProvider.overrideWithValue(fakeFirestore),
          authServiceProvider.overrideWithValue(mockAuthService),
          lineLiveVehiclesProvider.overrideWith(
            (ref, param) => Stream.value(<VehicleModel>[]),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const Scaffold(body: FavoritesScreen()),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('FavoritesScreen', () {
    testWidgets('displays empty state when user has no favorites', (
      tester,
    ) async {
      when(() => mockAuthService.currentUser).thenReturn(null);

      when(
        () => mockAuthService.authStateChanges,
      ).thenAnswer((_) => Stream.value(null));

      await pumpFavoritesScreen(tester);

      expect(find.text('Aucun favori pour le moment.'), findsOneWidget);
    });

    testWidgets('displays favorite lines and stations', (tester) async {
      mockAuthenticatedUser();

      await fakeFirestore
          .collection(FirestorePaths.lines)
          .doc(testLine.id)
          .set(testLine.toMap());

      await fakeFirestore
          .collection(FirestorePaths.stations)
          .doc(testStation.id)
          .set(testStation.toMap());

      await fakeFirestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection(FirestorePaths.favorites)
          .doc('line_${testLine.id}')
          .set({
            'id': 'line_${testLine.id}',
            'targetId': testLine.id,
            'type': FavoriteType.line.name,
            'createdAt': now,
          });

      await fakeFirestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection(FirestorePaths.favorites)
          .doc('station_${testStation.id}')
          .set({
            'id': 'station_${testStation.id}',
            'targetId': testStation.id,
            'type': FavoriteType.station.name,
            'createdAt': now,
          });

      await pumpFavoritesScreen(tester);

      expect(find.text('M2 - Metro 2 Ariana'), findsOneWidget);
      expect(find.text('Station Ariana'), findsOneWidget);
    });

    testWidgets('navigates to line details on tap', (tester) async {
      mockAuthenticatedUser();

      await fakeFirestore
          .collection(FirestorePaths.lines)
          .doc(testLine.id)
          .set(testLine.toMap());

      await fakeFirestore
          .collection(FirestorePaths.users)
          .doc(userId)
          .collection(FirestorePaths.favorites)
          .doc('line_${testLine.id}')
          .set({
            'id': 'line_${testLine.id}',
            'targetId': testLine.id,
            'type': FavoriteType.line.name,
            'createdAt': now,
          });

      await pumpFavoritesScreen(tester);

      await tester.tap(find.text('M2 - Metro 2 Ariana'));
      await tester.pumpAndSettle();

      expect(find.byType(LineDetailsScreen), findsOneWidget);
      expect(find.text('Metro • M2'), findsOneWidget);
    });
  });
}
