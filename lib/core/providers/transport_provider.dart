import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/transport/data/transport_service.dart';
import '../../features/transport/domain/line_model.dart';
import '../../features/transport/domain/station_model.dart';
import 'auth_provider.dart';


final transportServiceProvider = Provider<TransportService>((ref) {
  return TransportService(firestore: ref.watch(firestoreProvider));
});


final linesProvider = StreamProvider<List<LineModel>>((ref) {
  return ref.watch(transportServiceProvider).watchLines();
});

final stationsProvider = StreamProvider<List<StationModel>>((ref) {
  return ref.watch(transportServiceProvider).watchStations();
});


final activeLinesProvider = Provider<AsyncValue<List<LineModel>>>((ref) {
  return ref
      .watch(linesProvider)
      .whenData((lines) => lines.where((line) => line.isActive).toList());
});


final activeStationsProvider = Provider<AsyncValue<List<StationModel>>>((ref) {
  return ref
      .watch(stationsProvider)
      .whenData(
        (stations) => stations.where((station) => station.isActive).toList(),
      );
});
