import 'package:flutter_test/flutter_test.dart';
import 'package:waselni/features/itinerary/domain/itinerary_service.dart';
import 'package:waselni/features/transport/domain/line_model.dart';
import 'package:waselni/features/transport/domain/station_model.dart';
import 'package:waselni/features/transport/domain/transport_type.dart';

void main() {
  group('ItineraryService', () {
    final now = DateTime(2026, 11, 7);

    final stationPassage = StationModel(
      id: 'st_passage',
      name: 'Passage',
      latitude: 36.8065,
      longitude: 10.1815,
      createdAt: now,
      updatedAt: now,
    );

    final stationMohamedV = StationModel(
      id: 'st_mohamed_v',
      name: 'Mohamed V',
      latitude: 36.8188,
      longitude: 10.1795,
      createdAt: now,
      updatedAt: now,
    );

    final stationAriana = StationModel(
      id: 'st_ariana',
      name: 'Ariana',
      latitude: 36.8665,
      longitude: 10.1915,
      createdAt: now,
      updatedAt: now,
    );

    final stationMarsa = StationModel(
      id: 'st_marsa',
      name: 'La Marsa',
      latitude: 36.8781,
      longitude: 10.3247,
      createdAt: now,
      updatedAt: now,
    );

    final stationTunisMarine = StationModel(
      id: 'st_marine',
      name: 'Tunis Marine',
      latitude: 36.8015,
      longitude: 10.1915,
      createdAt: now,
      updatedAt: now,
    );

    // Metro Line 2: Passage -> Mohamed V -> Ariana
    final metroLine2 = LineModel(
      id: 'metro_2',
      name: 'Passage - Ariana',
      code: 'M2',
      transportType: TransportType.metro,
      stationIds: ['st_passage', 'st_mohamed_v', 'st_ariana'],
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    // TGM Line: Tunis Marine -> La Marsa
    final tgmLine = LineModel(
      id: 'tgm_1',
      name: 'Tunis Marine - La Marsa',
      code: 'TGM',
      transportType: TransportType.tgm,
      stationIds: ['st_marine', 'st_marsa'],
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    // Bus Line 1: Tunis Marine -> Passage
    final busLine1 = LineModel(
      id: 'bus_1',
      name: 'Tunis Marine - Passage',
      code: 'B1',
      transportType: TransportType.bus,
      stationIds: ['st_marine', 'st_passage'],
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    final allStations = [
      stationPassage,
      stationMohamedV,
      stationAriana,
      stationMarsa,
      stationTunisMarine,
    ];

    final allLines = [metroLine2, tgmLine, busLine1];

    test('returns empty when departure equals arrival', () {
      final routes = ItineraryService.findRoutes(
        fromStation: stationPassage,
        toStation: stationPassage,
        lines: allLines,
        stations: allStations,
      );

      expect(routes, isEmpty);
    });

    test('finds direct route on single line (0 transfer)', () {
      final routes = ItineraryService.findRoutes(
        fromStation: stationPassage,
        toStation: stationAriana,
        lines: allLines,
        stations: allStations,
      );

      expect(routes, isNotEmpty);
      final best = routes.first;
      expect(best.isDirect, isTrue);
      expect(best.transferCount, 0);
      expect(best.legs.length, 1);
      expect(best.legs.first.line.code, 'M2');
      expect(best.legs.first.intermediateStations.length, 1);
      expect(best.legs.first.intermediateStations.first.name, 'Mohamed V');
    });

    test('finds 1-transfer multimodal route (TGM + Bus / Metro)', () {
      // From La Marsa to Ariana:
      // TGM (La Marsa -> Tunis Marine) + Bus B1 (Tunis Marine -> Passage) or Metro M2
      // Let's test from La Marsa to Passage:
      final routes = ItineraryService.findRoutes(
        fromStation: stationMarsa,
        toStation: stationPassage,
        lines: allLines,
        stations: allStations,
      );

      expect(routes, isNotEmpty);
      final transferRoute = routes.firstWhere((r) => r.transferCount == 1);
      expect(transferRoute.legs.length, 2);
      expect(transferRoute.legs[0].line.code, 'TGM');
      expect(transferRoute.legs[0].toStation.name, 'Tunis Marine');
      expect(transferRoute.legs[1].line.code, 'B1');
      expect(transferRoute.legs[1].fromStation.name, 'Tunis Marine');
      expect(transferRoute.legs[1].toStation.name, 'Passage');
    });

    test('respects transportTypeFilter for direct search', () {
      final routes = ItineraryService.findRoutes(
        fromStation: stationPassage,
        toStation: stationAriana,
        lines: allLines,
        stations: allStations,
        transportTypeFilter: TransportType.bus, // M2 is metro, so no direct bus
      );

      expect(routes, isEmpty);
    });
  });
}

