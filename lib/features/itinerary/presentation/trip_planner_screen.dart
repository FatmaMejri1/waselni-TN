import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/transport_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../transport/domain/station_model.dart';
import '../../transport/domain/transport_type.dart';
import '../domain/itinerary_plan.dart';
import '../domain/itinerary_service.dart';
import 'widgets/itinerary_card.dart';

class TripPlannerScreen extends ConsumerStatefulWidget {
  final StationModel? initialDeparture;
  final StationModel? initialArrival;

  const TripPlannerScreen({
    super.key,
    this.initialDeparture,
    this.initialArrival,
  });

  @override
  ConsumerState<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends ConsumerState<TripPlannerScreen> {
  StationModel? _departure;
  StationModel? _arrival;
  TransportType? _selectedMode;

  @override
  void initState() {
    super.initState();
    _departure = widget.initialDeparture;
    _arrival = widget.initialArrival;
  }

  void _swapStations() {
    setState(() {
      final temp = _departure;
      _departure = _arrival;
      _arrival = temp;
    });
  }

  Future<void> _showStationPicker({required bool isDeparture}) async {
    final stationsAsync = ref.read(activeStationsProvider);
    final stations = stationsAsync.asData?.value ?? [];

    if (stations.isEmpty) return;

    final selected = await showModalBottomSheet<StationModel>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _StationPickerSheet(
        stations: stations,
        title: isDeparture
            ? AppLocalizations.of(context)!.selectDeparture
            : AppLocalizations.of(context)!.selectArrival,
      ),
    );

    if (selected != null) {
      setState(() {
        if (isDeparture) {
          _departure = selected;
        } else {
          _arrival = selected;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final linesAsync = ref.watch(activeLinesProvider);
    final stationsAsync = ref.watch(activeStationsProvider);

    final lines = linesAsync.asData?.value ?? [];
    final stations = stationsAsync.asData?.value ?? [];

    List<ItineraryPlan> routes = [];
    if (_departure != null && _arrival != null) {
      routes = ItineraryService.findRoutes(
        fromStation: _departure!,
        toStation: _arrival!,
        lines: lines,
        stations: stations,
        transportTypeFilter: _selectedMode,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tripPlannerTitle),
      ),
      body: Column(
        children: [
          // Station Selection Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Visual track dots
                    Column(
                      children: [
                        const Icon(Icons.radio_button_checked,
                            size: 18, color: Colors.green),
                        Container(
                          width: 2,
                          height: 28,
                          color: colorScheme.outlineVariant,
                        ),
                        const Icon(Icons.place_rounded,
                            size: 18, color: Colors.red),
                      ],
                    ),
                    const SizedBox(width: 12),

                    // Departure & Arrival Selectors
                    Expanded(
                      child: Column(
                        children: [
                          _buildStationField(
                            label: l10n.departureStation,
                            station: _departure,
                            placeholder: l10n.selectDeparture,
                            onTap: () => _showStationPicker(isDeparture: true),
                            onClear: _departure != null
                                ? () => setState(() => _departure = null)
                                : null,
                          ),
                          const SizedBox(height: 8),
                          _buildStationField(
                            label: l10n.arrivalStation,
                            station: _arrival,
                            placeholder: l10n.selectArrival,
                            onTap: () => _showStationPicker(isDeparture: false),
                            onClear: _arrival != null
                                ? () => setState(() => _arrival = null)
                                : null,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),
                    // Swap Button
                    IconButton(
                      tooltip: l10n.swapStations,
                      icon: const Icon(Icons.swap_vert_rounded),
                      onPressed: (_departure != null || _arrival != null)
                          ? _swapStations
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Mode Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        label: 'Tous',
                        icon: Icons.all_inclusive_rounded,
                        isSelected: _selectedMode == null,
                        onTap: () => setState(() => _selectedMode = null),
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        label: l10n.bus,
                        icon: Icons.directions_bus_rounded,
                        isSelected: _selectedMode == TransportType.bus,
                        onTap: () => setState(() => _selectedMode = TransportType.bus),
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        label: l10n.metro,
                        icon: Icons.tram_rounded,
                        isSelected: _selectedMode == TransportType.metro,
                        onTap: () => setState(() => _selectedMode = TransportType.metro),
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        label: l10n.train,
                        icon: Icons.train_rounded,
                        isSelected: _selectedMode == TransportType.train,
                        onTap: () => setState(() => _selectedMode = TransportType.train),
                      ),
                      const SizedBox(width: 6),
                      _buildFilterChip(
                        label: l10n.tgm,
                        icon: Icons.directions_railway_rounded,
                        isSelected: _selectedMode == TransportType.tgm,
                        onTap: () => setState(() => _selectedMode = TransportType.tgm),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Route Results or Empty State View
          Expanded(
            child: _buildResultsView(context, l10n, routes),
          ),
        ],
      ),
    );
  }

  Widget _buildStationField({
    required String label,
    required StationModel? station,
    required String placeholder,
    required VoidCallback onTap,
    required VoidCallback? onClear,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                station != null ? station.name : placeholder,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: station != null ? FontWeight.w600 : FontWeight.normal,
                  color: station != null ? theme.textTheme.bodyMedium?.color : Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (station != null && onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.close_rounded, size: 16, color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return FilterChip(
      visualDensity: VisualDensity.compact,
      label: Text(label, style: const TextStyle(fontSize: 11)),
      avatar: Icon(icon, size: 14),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: theme.colorScheme.primaryContainer,
    );
  }

  Widget _buildResultsView(
    BuildContext context,
    AppLocalizations l10n,
    List<ItineraryPlan> routes,
  ) {
    if (_departure == null || _arrival == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.alt_route_rounded, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                l10n.selectBothStations,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    if (_departure!.id == _arrival!.id) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline_rounded, size: 48, color: Colors.green.shade600),
              const SizedBox(height: 12),
              Text(
                l10n.sameStationSelected,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    if (routes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off_rounded, size: 48, color: Colors.orange.shade400),
              const SizedBox(height: 12),
              Text(
                l10n.noRouteFound,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: routes.length,
      itemBuilder: (context, index) {
        return ItineraryCard(plan: routes[index]);
      },
    );
  }
}

class _StationPickerSheet extends StatefulWidget {
  final List<StationModel> stations;
  final String title;

  const _StationPickerSheet({
    required this.stations,
    required this.title,
  });

  @override
  State<_StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends State<_StationPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.isEmpty
        ? widget.stations
        : widget.stations
            .where((s) => s.name.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollCtrl) {
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                widget.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Rechercher une station...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final station = filtered[index];
                  return ListTile(
                    leading: const CircleAvatar(
                      radius: 16,
                      child: Icon(Icons.location_on_outlined, size: 18),
                    ),
                    title: Text(station.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${station.latitude.toStringAsFixed(4)}, ${station.longitude.toStringAsFixed(4)}'),
                    onTap: () => Navigator.of(context).pop(station),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

