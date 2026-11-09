import '../../transport/domain/line_model.dart';
import '../../transport/domain/station_model.dart';
import '../../transport/domain/transport_type.dart';

/// Represents a single segment/leg of a trip taken on a specific line.
class ItineraryLeg {
  final LineModel line;
  final TransportType transportType;
  final StationModel fromStation;
  final StationModel toStation;
  final List<StationModel> intermediateStations;
  final int durationMinutes;

  const ItineraryLeg({
    required this.line,
    required this.transportType,
    required this.fromStation,
    required this.toStation,
    this.intermediateStations = const [],
    required this.durationMinutes,
  });

  int get stopCount => intermediateStations.length + 1;
}

/// Represents a complete multimodal route recommendation from point A to B.
class ItineraryPlan {
  final String id;
  final StationModel fromStation;
  final StationModel toStation;
  final List<ItineraryLeg> legs;
  final int totalDurationMinutes;
  final int transferCount;

  const ItineraryPlan({
    required this.id,
    required this.fromStation,
    required this.toStation,
    required this.legs,
    required this.totalDurationMinutes,
    required this.transferCount,
  });

  bool get isDirect => transferCount == 0;
  int get totalStops => legs.fold(0, (sum, leg) => sum + leg.stopCount);
}

