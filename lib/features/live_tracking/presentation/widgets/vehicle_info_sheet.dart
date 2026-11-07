import 'package:flutter/material.dart';

import '../../../transport/domain/transport_type.dart';
import '../../domain/vehicle_model.dart';

/// Interactive bottom card displaying live GPS details for a selected vehicle.
class VehicleInfoSheet extends StatelessWidget {
  final VehicleModel vehicle;
  final VoidCallback onClose;
  final VoidCallback? onCenterOnVehicle;

  const VehicleInfoSheet({
    super.key,
    required this.vehicle,
    required this.onClose,
    this.onCenterOnVehicle,
  });

  String _formatBearing(double deg) {
    if (deg >= 337.5 || deg < 22.5) return 'Nord (${deg.round()}°)';
    if (deg >= 22.5 && deg < 67.5) return 'Nord-Est (${deg.round()}°)';
    if (deg >= 67.5 && deg < 112.5) return 'Est (${deg.round()}°)';
    if (deg >= 112.5 && deg < 157.5) return 'Sud-Est (${deg.round()}°)';
    if (deg >= 157.5 && deg < 202.5) return 'Sud (${deg.round()}°)';
    if (deg >= 202.5 && deg < 247.5) return 'Sud-Ouest (${deg.round()}°)';
    if (deg >= 247.5 && deg < 292.5) return 'Ouest (${deg.round()}°)';
    return 'Nord-Ouest (${deg.round()}°)';
  }

  Color _getTypeColor() {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getTypeColor();

    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar: Line Badge + ID + Close
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    vehicle.lineCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicle.lineName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'ID: ${vehicle.id} • ${vehicle.transportType.name.toUpperCase()}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: onClose,
                ),
              ],
            ),
            const Divider(height: 20),

            // Destination
            if (vehicle.destination.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.flag_rounded, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(
                    'Direction : ',
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: Text(
                      vehicle.destination,
                      style: theme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // Real-time Arrival & ETA Estimation
            if (vehicle.etaMinutes != null || vehicle.nextStationName != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.timer_outlined, color: color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                vehicle.formattedRemainingTime ?? 'En approche',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                              if (vehicle.formattedArrivalTime != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: color.withValues(alpha: 0.4)),
                                  ),
                                  child: Text(
                                    '${vehicle.formattedArrivalTime}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: color,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (vehicle.nextStationName != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              'Prochain arrêt : ${vehicle.nextStationName}${vehicle.distanceToNextMeters != null ? ' (${(vehicle.distanceToNextMeters! / 1000).toStringAsFixed(1)} km)' : ''}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Real-time GPS Telemetry Metrics
            Row(
              children: [
                // Speed
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.speed_rounded, size: 14, color: Colors.blue),
                            const SizedBox(width: 4),
                            Text(
                              'Vitesse',
                              style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${vehicle.speed.toStringAsFixed(1)} km/h',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Heading / Direction
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.explore_rounded, size: 14, color: Colors.teal),
                            const SizedBox(width: 4),
                            Text(
                              'Cap',
                              style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatBearing(vehicle.bearing),
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Freshness Indicator + Recenter Button
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: vehicle.isFresh ? Colors.green : Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  vehicle.isFresh
                      ? 'GPS en direct (${vehicle.signalAgeSeconds}s)'
                      : 'GPS reçu il y a ${vehicle.signalAgeSeconds}s',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: vehicle.isFresh ? Colors.green.shade700 : Colors.orange.shade800,
                  ),
                ),
                if (vehicle.isCrowded) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Forte affluence',
                      style: TextStyle(fontSize: 10, color: Colors.red.shade800, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                const Spacer(),
                if (onCenterOnVehicle != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    icon: const Icon(Icons.gps_fixed_rounded, size: 16),
                    label: const Text('Centrer'),
                    onPressed: onCenterOnVehicle,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

