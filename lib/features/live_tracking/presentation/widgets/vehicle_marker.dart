import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../transport/domain/transport_type.dart';
import '../../domain/vehicle_model.dart';

/// Interactive custom marker for a transport vehicle on flutter_map.
class VehicleMarker extends StatelessWidget {
  final VehicleModel vehicle;
  final bool isSelected;
  final VoidCallback onTap;

  const VehicleMarker({
    super.key,
    required this.vehicle,
    this.isSelected = false,
    required this.onTap,
  });

  Color _getColor() {
    switch (vehicle.transportType) {
      case TransportType.bus:
        return Colors.blue.shade700;
      case TransportType.metro:
        return Colors.green.shade700;
      case TransportType.train:
        return Colors.purple.shade700;
      case TransportType.tgm:
        return Colors.amber.shade800;
      case TransportType.other:
        return Colors.blueGrey;
    }
  }

  IconData _getIcon() {
    switch (vehicle.transportType) {
      case TransportType.bus:
        return Icons.directions_bus_rounded;
      case TransportType.metro:
        return Icons.tram_rounded;
      case TransportType.train:
        return Icons.train_rounded;
      case TransportType.tgm:
        return Icons.directions_railway_rounded;
      case TransportType.other:
        return Icons.navigation_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Badge with line code and optional ETA
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    vehicle.lineCode,
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (vehicle.etaMinutes != null) ...[
                    Text(
                      ' • ',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      vehicle.formattedRemainingTime ?? '',
                      style: TextStyle(
                        color: vehicle.etaMinutes! <= 2
                            ? Colors.green.shade700
                            : color,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          // Vehicle Circle with Direction Arrow
          SizedBox(
            width: isSelected ? 46 : 40,
            height: isSelected ? 46 : 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer circle
                Container(
                  width: isSelected ? 40 : 34,
                  height: isSelected ? 40 : 34,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: isSelected ? 3 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: isSelected ? 0.6 : 0.35),
                        blurRadius: isSelected ? 8 : 4,
                        spreadRadius: isSelected ? 2 : 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    _getIcon(),
                    color: Colors.white,
                    size: isSelected ? 20 : 16,
                  ),
                ),
                // Direction indicator pointer
                if (vehicle.speed > 5)
                  Transform.rotate(
                    angle: (vehicle.bearing * (math.pi / 180)),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Colors.yellowAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

