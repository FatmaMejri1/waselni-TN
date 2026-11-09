import 'package:flutter/material.dart';

import '../../../../core/constants/routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../transport/domain/transport_type.dart';
import '../../domain/itinerary_plan.dart';

class ItineraryCard extends StatefulWidget {
  final ItineraryPlan plan;

  const ItineraryCard({super.key, required this.plan});

  @override
  State<ItineraryCard> createState() => _ItineraryCardState();
}

class _ItineraryCardState extends State<ItineraryCard> {
  bool _isExpanded = false;

  Color _getTypeColor(TransportType type) {
    switch (type) {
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

  IconData _getTypeIcon(TransportType type) {
    switch (type) {
      case TransportType.bus:
        return Icons.directions_bus_rounded;
      case TransportType.metro:
        return Icons.tram_rounded;
      case TransportType.train:
        return Icons.train_rounded;
      case TransportType.tgm:
        return Icons.directions_railway_rounded;
      case TransportType.other:
        return Icons.directions_transit_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final plan = widget.plan;

    return Card(
      elevation: 1.5,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Line mode badges + Total duration pill
              Row(
                children: [
                  // Badges of lines in sequence
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (var i = 0; i < plan.legs.length; i++) ...[
                          _buildLineBadge(plan.legs[i]),
                          if (i < plan.legs.length - 1)
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: colorScheme.onSurfaceVariant,
                            ),
                        ],
                      ],
                    ),
                  ),

                  // Duration Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 15,
                          color: colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${plan.totalDurationMinutes} min',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Departure & Arrival text summary
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${plan.fromStation.name} ➔ ${plan.toStation.name}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Transfer count / status chip + Expand toggle
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: plan.isDirect
                          ? Colors.green.shade50
                          : Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: plan.isDirect
                            ? Colors.green.shade300
                            : Colors.amber.shade400,
                      ),
                    ),
                    child: Text(
                      l10n.transferCount(plan.transferCount),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: plan.isDirect
                            ? Colors.green.shade800
                            : Colors.amber.shade900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${plan.totalStops} arrêts',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),

              // Expanded Detailed Step-by-Step Timeline
              if (_isExpanded) ...[
                const Divider(height: 24),
                for (var i = 0; i < plan.legs.length; i++) ...[
                  _buildLegDetail(context, l10n, plan.legs[i], i + 1, plan.legs.length),
                  if (i < plan.legs.length - 1) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.transfer_within_a_station_rounded,
                              size: 16, color: Colors.amber),
                          const SizedBox(width: 8),
                          Text(
                            l10n.transferAt(plan.legs[i].toStation.name),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                          const Text(' (~5 min)', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLineBadge(ItineraryLeg leg) {
    final color = _getTypeColor(leg.transportType);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getTypeIcon(leg.transportType), size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            leg.line.code,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegDetail(
    BuildContext context,
    AppLocalizations l10n,
    ItineraryLeg leg,
    int stepNumber,
    int totalSteps,
  ) {
    final color = _getTypeColor(leg.transportType);
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildLineBadge(leg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  leg.line.name,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '~${leg.durationMinutes} min',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Departure stop
          Row(
            children: [
              const Icon(Icons.radio_button_checked, size: 14, color: Colors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Départ : ${leg.fromStation.name}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),

          // Intermediate stations count
          if (leg.intermediateStations.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(left: 6, top: 4, bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 2,
                    height: 16,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    l10n.stopsDuration(
                      leg.intermediateStations.length,
                      leg.durationMinutes,
                    ),
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],

          // Arrival stop
          Row(
            children: [
              const Icon(Icons.place_rounded, size: 14, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Arrivée : ${leg.toStation.name}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              icon: const Icon(Icons.map_outlined, size: 15),
              label: const Text('Voir la ligne & GPS en direct', style: TextStyle(fontSize: 11)),
              onPressed: () {
                Navigator.of(context).pushNamed(
                  Routes.lineDetails,
                  arguments: leg.line,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

