import 'dart:math' as math;

import '../../transport/domain/line_model.dart';
import '../../transport/domain/station_model.dart';
import '../../transport/domain/transport_type.dart';
import 'itinerary_plan.dart';

/// Service computing multimodal routing options between any two stations.
class ItineraryService {
  ItineraryService._();

  /// Calculates all direct and 1-transfer routes between [fromStation] and [toStation].
  static List<ItineraryPlan> findRoutes({
    required StationModel fromStation,
    required StationModel toStation,
    required List<LineModel> lines,
    required List<StationModel> stations,
    TransportType? transportTypeFilter,
  }) {
    if (fromStation.id == toStation.id) return [];

    final stationMap = {for (final s in stations) s.id: s};
    final activeLines = lines.where((l) => l.isActive).toList();

    final List<ItineraryPlan> results = [];

    // 1. Direct Routes Search (0 Transfer)
    final directCandidateLines = transportTypeFilter != null
        ? activeLines.where((l) => l.transportType == transportTypeFilter)
        : activeLines;

    for (final line in directCandidateLines) {
      final idxFrom = line.stationIds.indexOf(fromStation.id);
      final idxTo = line.stationIds.indexOf(toStation.id);

      if (idxFrom != -1 && idxTo != -1 && idxFrom != idxTo) {
        final List<StationModel> intermediates;
        if (idxFrom < idxTo) {
          final subIds = line.stationIds.sublist(idxFrom + 1, idxTo);
          intermediates = subIds
              .map((id) => stationMap[id])
              .whereType<StationModel>()
              .toList();
        } else {
          final subIds = line.stationIds.sublist(idxTo + 1, idxFrom).reversed;
          intermediates = subIds
              .map((id) => stationMap[id])
              .whereType<StationModel>()
              .toList();
        }

        final stopCount = intermediates.length + 1;
        // ~2.5 to 3 minutes per stop in Grand Tunis
        final duration = math.max(3, (stopCount * 2.8).round());

        final leg = ItineraryLeg(
          line: line,
          transportType: line.transportType,
          fromStation: fromStation,
          toStation: toStation,
          intermediateStations: intermediates,
          durationMinutes: duration,
        );

        results.add(
          ItineraryPlan(
            id: 'direct_${line.id}_${fromStation.id}_${toStation.id}',
            fromStation: fromStation,
            toStation: toStation,
            legs: [leg],
            totalDurationMinutes: duration,
            transferCount: 0,
          ),
        );
      }
    }

    // 2. Multimodal 1-Transfer Routes Search (1 Correspondance)
    // Find lines departing from fromStation and lines arriving at toStation
    final linesFromA = activeLines
        .where((l) => l.stationIds.contains(fromStation.id))
        .toList();
    final linesToB = activeLines
        .where((l) => l.stationIds.contains(toStation.id))
        .toList();

    final seenCombinations = <String>{};

    for (final line1 in linesFromA) {
      if (transportTypeFilter != null && line1.transportType != transportTypeFilter) {
        continue;
      }

      for (final line2 in linesToB) {
        if (line1.id == line2.id) continue;
        if (transportTypeFilter != null && line2.transportType != transportTypeFilter) {
          continue;
        }

        // Find transfer stations in common
        final transferStationIds = line1.stationIds.where((id) {
          return id != fromStation.id &&
              id != toStation.id &&
              line2.stationIds.contains(id);
        }).toList();

        for (final transferId in transferStationIds) {
          final transferStation = stationMap[transferId];
          if (transferStation == null) continue;

          final comboKey = '${line1.id}_${transferId}_${line2.id}';
          if (seenCombinations.contains(comboKey)) continue;
          seenCombinations.add(comboKey);

          // Leg 1: fromStation -> transferStation
          final idxA = line1.stationIds.indexOf(fromStation.id);
          final idxT1 = line1.stationIds.indexOf(transferId);
          if (idxA == -1 || idxT1 == -1) continue;

          final subIds1 = idxA < idxT1
              ? line1.stationIds.sublist(idxA + 1, idxT1)
              : line1.stationIds.sublist(idxT1 + 1, idxA).reversed;
          final intermediates1 = subIds1
              .map((id) => stationMap[id])
              .whereType<StationModel>()
              .toList();
          final duration1 = math.max(3, ((intermediates1.length + 1) * 2.8).round());

          final leg1 = ItineraryLeg(
            line: line1,
            transportType: line1.transportType,
            fromStation: fromStation,
            toStation: transferStation,
            intermediateStations: intermediates1,
            durationMinutes: duration1,
          );

          // Leg 2: transferStation -> toStation
          final idxT2 = line2.stationIds.indexOf(transferId);
          final idxB = line2.stationIds.indexOf(toStation.id);
          if (idxT2 == -1 || idxB == -1) continue;

          final subIds2 = idxT2 < idxB
              ? line2.stationIds.sublist(idxT2 + 1, idxB)
              : line2.stationIds.sublist(idxB + 1, idxT2).reversed;
          final intermediates2 = subIds2
              .map((id) => stationMap[id])
              .whereType<StationModel>()
              .toList();
          final duration2 = math.max(3, ((intermediates2.length + 1) * 2.8).round());

          final leg2 = ItineraryLeg(
            line: line2,
            transportType: line2.transportType,
            fromStation: transferStation,
            toStation: toStation,
            intermediateStations: intermediates2,
            durationMinutes: duration2,
          );

          // Total duration = Leg 1 + 5 min correspondence dwell time + Leg 2
          const transferDwellMinutes = 5;
          final totalDuration = duration1 + transferDwellMinutes + duration2;

          results.add(
            ItineraryPlan(
              id: 'transfer_${line1.id}_${transferId}_${line2.id}',
              fromStation: fromStation,
              toStation: toStation,
              legs: [leg1, leg2],
              totalDurationMinutes: totalDuration,
              transferCount: 1,
            ),
          );
        }
      }
    }

    // 3. Sorting: Direct routes first, then shortest duration, then fewest stops
    results.sort((a, b) {
      final transferComp = a.transferCount.compareTo(b.transferCount);
      if (transferComp != 0) return transferComp;

      final durationComp = a.totalDurationMinutes.compareTo(b.totalDurationMinutes);
      if (durationComp != 0) return durationComp;

      return a.totalStops.compareTo(b.totalStops);
    });

    return results;
  }
}

