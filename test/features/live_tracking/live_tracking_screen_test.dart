import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/core/providers/live_tracking_provider.dart';
import 'package:waselni/core/providers/transport_provider.dart';
import 'package:waselni/features/live_tracking/domain/vehicle_model.dart';
import 'package:waselni/features/live_tracking/presentation/live_tracking_screen.dart';
import 'package:waselni/features/transport/domain/station_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';

class _MockSelectedVehicleNotifier extends SelectedVehicleNotifier {
  final VehicleModel? _initial;
  _MockSelectedVehicleNotifier(this._initial);

  @override
  VehicleModel? build() => _initial;
}

void main() {
  final testVehicles = [
    VehicleModel(
      id: 'BUS-102-A',
      lineId: 'line_102',
      lineCode: '102',
      lineName: 'Passage - Manouba',
      transportType: TransportType.bus,
      latitude: 36.8065,
      longitude: 10.1815,
      speed: 34.0,
      bearing: 90.0,
      lastUpdated: DateTime.now(),
      destination: 'Manouba',
    ),
    VehicleModel(
      id: 'METRO-L1-B',
      lineId: 'metro_1',
      lineCode: 'L1',
      lineName: 'Barcelone - Ben Arous',
      transportType: TransportType.metro,
      latitude: 36.7865,
      longitude: 10.1848,
      speed: 40.0,
      bearing: 180.0,
      lastUpdated: DateTime.now(),
      destination: 'Ben Arous',
    ),
  ];

  Widget buildWidget({VehicleModel? selected}) {
    return ProviderScope(
      overrides: [
        liveVehiclesProvider.overrideWith((ref) => Stream.value(testVehicles)),
        activeStationsProvider.overrideWithValue(const AsyncData<List<StationModel>>([])),
        if (selected != null)
          selectedVehicleProvider.overrideWith(() => _MockSelectedVehicleNotifier(selected)),
      ],
      child: const MaterialApp(
        home: LiveTrackingScreen(),
      ),
    );
  }

  group('LiveTrackingScreen', () {
    testWidgets('renders filter chips and vehicle markers', (tester) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.text('Navigation & GPS en direct'), findsOneWidget);
      expect(find.text('Tous'), findsOneWidget);
      expect(find.text('Bus'), findsOneWidget);
      expect(find.text('Métro'), findsOneWidget);
      expect(find.text('Train'), findsOneWidget);
      expect(find.text('TGM'), findsOneWidget);
      expect(find.text('102'), findsOneWidget);
      expect(find.text('L1'), findsOneWidget);
      expect(find.text('2 véhicules en direct'), findsOneWidget);
    });

    testWidgets('displays VehicleInfoSheet when a vehicle is selected', (tester) async {
      await tester.pumpWidget(buildWidget(selected: testVehicles.first));
      await tester.pumpAndSettle();

      expect(find.text('Passage - Manouba'), findsOneWidget);
      expect(find.text('34.0 km/h'), findsOneWidget);
      expect(find.text('Direction : '), findsOneWidget);
      expect(find.text('Manouba'), findsOneWidget);
      expect(find.text('Centrer'), findsOneWidget);
    });
  });
}
