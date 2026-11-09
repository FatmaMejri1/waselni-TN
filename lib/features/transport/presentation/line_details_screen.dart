import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/routes.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/favorite_provider.dart';
import '../../../core/providers/live_tracking_provider.dart';
import '../../../core/providers/report_provider.dart';
import '../../../core/providers/schedule_provider.dart';
import '../../../core/providers/transport_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../favorites/domain/favorite_type.dart';
import '../../live_tracking/domain/eta_calculator.dart';
import '../../live_tracking/domain/vehicle_model.dart';
import '../../live_tracking/presentation/widgets/vehicle_info_sheet.dart';
import '../../live_tracking/presentation/widgets/vehicle_marker.dart';
import '../../reports/domain/report_model.dart';
import '../../reports/presentation/widgets/report_card.dart';
import '../domain/line_model.dart';
import '../domain/station_model.dart';
import '../domain/transport_type.dart';

class LineDetailsArguments {
  const LineDetailsArguments({
    required this.line,
    this.initialTabIndex = 0,
  });

  final LineModel line;
  final int initialTabIndex;
}

class LineDetailsScreen extends ConsumerStatefulWidget {
  const LineDetailsScreen({
    super.key,
    required this.line,
    this.initialTabIndex = 0,
  });

  final LineModel line;
  final int initialTabIndex;

  @override
  ConsumerState<LineDetailsScreen> createState() => _LineDetailsScreenState();
}

class _LineDetailsScreenState extends ConsumerState<LineDetailsScreen> {
  VehicleModel? _selectedVehicle;

  IconData get _transportIcon => switch (widget.line.transportType) {
        TransportType.bus => Icons.directions_bus,
        TransportType.metro => Icons.subway,
        TransportType.train => Icons.train,
        TransportType.tgm => Icons.directions_railway,
        TransportType.other => Icons.commute,
      };

  Color get _transportColor => switch (widget.line.transportType) {
        TransportType.bus => Colors.blue.shade700,
        TransportType.metro => Colors.green.shade700,
        TransportType.train => Colors.purple.shade700,
        TransportType.tgm => Colors.amber.shade800,
        TransportType.other => Colors.blueGrey.shade700,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final stationsAsync = ref.watch(stationsProvider);
    final schedulesAsync = ref.watch(approvedSchedulesProvider);
    final favoritesAsync = ref.watch(userFavoritesProvider);
    final isFav = favoritesAsync.asData?.value.any(
          (f) => f.targetId == widget.line.id && f.type.name == 'line',
        ) ??
        false;

    final allStations = stationsAsync.asData?.value ?? [];
    final stationMap = {for (final s in allStations) s.id: s};
    final lineStations = widget.line.stationIds
        .map((id) => stationMap[id])
        .whereType<StationModel>()
        .toList();

    final stationCoordinates = lineStations
        .where((s) => s.latitude != 0 && s.longitude != 0)
        .map((s) => [s.latitude, s.longitude])
        .toList();

    final vehiclesAsync = ref.watch(
      lineLiveVehiclesProvider(LineVehiclesParam(
        lineId: widget.line.id,
        lineCode: widget.line.code,
        lineName: widget.line.name,
        transportType: widget.line.transportType,
        stationCoordinates: stationCoordinates,
      )),
    );

    final rawVehicles = vehiclesAsync.value ?? [];
    final vehicles = rawVehicles
        .map((v) => EtaCalculator.enrichVehicleWithEta(v, lineStations))
        .toList();

    final activeVehicle = _selectedVehicle != null
        ? vehicles.firstWhere(
            (v) => v.id == _selectedVehicle!.id,
            orElse: () => _selectedVehicle!,
          )
        : (vehicles.isNotEmpty ? vehicles.first : null);

    final stationEtas = activeVehicle != null
        ? EtaCalculator.calculateStationEtas(
            vehicle: activeVehicle,
            stations: lineStations,
          )
        : <String, StationEta>{};

    final reportsAsync = ref.watch(lineReportsProvider(widget.line.id));
    final lineReports = reportsAsync.asData?.value ?? [];

    return DefaultTabController(
      length: 4,
      initialIndex: widget.initialTabIndex,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.line.name),
          actions: [
            IconButton(
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : null,
              ),
              tooltip: isFav ? l10n.removedFromFavorites : l10n.addedToFavorites,
              onPressed: () {
                final authState = ref.read(authStateProvider);
                final userId = authState.asData?.value?.uid;
                if (userId == null) return;
                if (isFav) {
                  ref.read(favoriteServiceProvider).removeFavorite(
                        userId: userId,
                        targetId: widget.line.id,
                        type: FavoriteType.line,
                      );
                } else {
                  ref.read(favoriteServiceProvider).addFavorite(
                        userId: userId,
                        targetId: widget.line.id,
                        type: FavoriteType.line,
                      );
                }
              },
            ),
          ],
          bottom: TabBar(
            indicatorColor: colorScheme.primary,
            labelColor: colorScheme.primary,
            unselectedLabelColor: colorScheme.onSurfaceVariant,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(
                icon: const Icon(Icons.navigation_rounded),
                text: l10n.liveMapTab,
              ),
              Tab(
                icon: const Icon(Icons.location_on_rounded),
                text: l10n.stationsTab,
              ),
              Tab(
                icon: const Icon(Icons.access_time_rounded),
                text: l10n.schedulesTab,
              ),
              Tab(
                icon: Badge(
                  isLabelVisible: lineReports.isNotEmpty,
                  label: Text('${lineReports.length}'),
                  backgroundColor: Colors.red.shade700,
                  child: const Icon(Icons.warning_amber_rounded),
                ),
                text: lineReports.isNotEmpty
                    ? '${l10n.liveIncidentsTab} (${lineReports.length})'
                    : l10n.liveIncidentsTab,
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            // Compact Line Header Banner
            _buildHeaderBanner(context, l10n),

            // Live Incident Warning Alert (if any active incident)
            if (lineReports.isNotEmpty)
              Container(
                key: const Key('line_incident_banner'),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.amber.shade300,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.amber.shade900,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.lineIncidentsActive(lineReports.length),
                        style: TextStyle(
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: lineReports.first.type.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        lineReports.first.type.label(context),
                        style: TextStyle(
                          color: lineReports.first.type.color,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Tabs Content
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Live Interactive GPS Map for this line
                  _buildLiveMapTab(context, stationsAsync, vehicles, lineReports),

                  // Tab 2: Stations List with Real-time ETAs
                  _buildStationsTab(context, l10n, stationsAsync, stationEtas, lineReports),

                  // Tab 3: Schedules List
                  _buildSchedulesTab(context, l10n, schedulesAsync),

                  // Tab 4: Live Incidents & Community Reports
                  _buildIncidentsTab(context, l10n, reportsAsync, lineReports),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: _transportColor.withValues(alpha: 0.15),
            child: Icon(_transportIcon, color: _transportColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.line.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _transportColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.line.code,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.line.transportType.displayName} • ${widget.line.code}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (widget.line.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    widget.line.description,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Chip(
            visualDensity: VisualDensity.compact,
            label: Text(
              widget.line.isActive ? l10n.activeStatus : l10n.inactiveStatus,
              style: TextStyle(
                fontSize: 11,
                color: widget.line.isActive
                    ? Colors.green.shade800
                    : Colors.red.shade800,
              ),
            ),
            backgroundColor: widget.line.isActive
                ? Colors.green.shade50
                : Colors.red.shade50,
          ),
        ],
      ),
    );
  }

  Widget _buildLiveMapTab(
    BuildContext context,
    AsyncValue<List<StationModel>> stationsAsync,
    List<VehicleModel> vehicles,
    List<ReportModel> lineReports,
  ) {
    return stationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erreur : $e')),
      data: (stations) {
        final stationMap = {for (final s in stations) s.id: s};
        final lineStations = widget.line.stationIds
            .map((id) => stationMap[id])
            .whereType<StationModel>()
            .toList();

        final stationCoordinates = lineStations
            .where((s) => s.latitude != 0 && s.longitude != 0)
            .map((s) => [s.latitude, s.longitude])
            .toList();

        final points = stationCoordinates
            .map((coords) => LatLng(coords[0], coords[1]))
            .toList();

        final initialCenter = points.isNotEmpty
            ? points[points.length ~/ 2]
            : const LatLng(36.8065, 10.1815);

        return Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: initialCenter,
                initialZoom: 13.0,
                minZoom: 7,
                maxZoom: 18,
                onTap: (_, _) {
                  if (_selectedVehicle != null) {
                    setState(() => _selectedVehicle = null);
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.waselni.app',
                  maxZoom: 19,
                ),

                // Line Route Polyline
                if (points.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: points,
                        strokeWidth: 4.5,
                        color: _transportColor,
                      ),
                    ],
                  ),

                // Station markers on this line
                MarkerLayer(
                  markers: lineStations.asMap().entries.map((entry) {
                    final idx = entry.key + 1;
                    final st = entry.value;
                    final hasIncident =
                        lineReports.any((r) => r.stationId == st.id);

                    return Marker(
                      point: LatLng(st.latitude, st.longitude),
                      width: 32,
                      height: 32,
                      child: Tooltip(
                        message: hasIncident
                            ? '$idx. ${st.name} ⚠️ (Incident)'
                            : '$idx. ${st.name}',
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: hasIncident
                                      ? Colors.orange.shade800
                                      : _transportColor,
                                  width: hasIncident ? 3.0 : 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$idx',
                                style: TextStyle(
                                  color: hasIncident
                                      ? Colors.orange.shade900
                                      : _transportColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (hasIncident)
                              Positioned(
                                top: -2,
                                right: -2,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.warning_amber_rounded,
                                    size: 10,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Real-time Vehicle Markers on this line
                MarkerLayer(
                  markers: vehicles.map((vehicle) {
                    final isSelected = _selectedVehicle?.id == vehicle.id;
                    return Marker(
                      point: LatLng(vehicle.latitude, vehicle.longitude),
                      width: 78,
                      height: 74,
                      child: VehicleMarker(
                        vehicle: vehicle,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() => _selectedVehicle = vehicle);
                        },
                      ),
                    );
                  }).toList(),
                ),

                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),

            // Top Status Badge with Live ETA
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: vehicles.isNotEmpty ? Colors.green : Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          vehicles.isNotEmpty
                              ? (vehicles.first.nextStationName != null &&
                                      vehicles.first.formattedRemainingTime != null
                                  ? '${widget.line.code} • ${vehicles.first.formattedRemainingTime} (${vehicles.first.formattedArrivalTime}) ➔ ${vehicles.first.nextStationName}'
                                  : '${vehicles.length} en direct sur ${widget.line.code}')
                              : 'Recherche GPS en cours...',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Interactive Bottom Sheet when vehicle tapped
            if (_selectedVehicle != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: VehicleInfoSheet(
                  vehicle: vehicles.firstWhere(
                    (v) => v.id == _selectedVehicle!.id,
                    orElse: () => _selectedVehicle!,
                  ),
                  onClose: () {
                    setState(() => _selectedVehicle = null);
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStationsTab(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<StationModel>> stationsAsync,
    Map<String, StationEta> stationEtas,
    List<ReportModel> lineReports,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    if (widget.line.stationIds.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.noStationsOnLine,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return stationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: Text(l10n.stationsLoadError)),
      data: (stations) {
        final stationMap = {for (final s in stations) s.id: s};

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: widget.line.stationIds.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final stationId = widget.line.stationIds[index];
            final station = stationMap[stationId];
            final title = station?.name ?? stationId;
            final eta = stationEtas[stationId];
            final stationIncident = lineReports
                .where((r) => r.stationId == stationId)
                .firstOrNull;

            Widget? trailingWidget;
            if (eta != null) {
              if (eta.isPassed) {
                trailingWidget = Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline, size: 12, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        l10n.stopPassed,
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                );
              } else if (eta.isNext) {
                trailingWidget = Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade400, width: 1.2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer, size: 13, color: Colors.green.shade800),
                      const SizedBox(width: 4),
                      Text(
                        l10n.incomingVehicleEta(eta.etaMinutes, eta.formattedArrivalTime),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                trailingWidget = Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _transportColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time, size: 12, color: _transportColor),
                      const SizedBox(width: 4),
                      Text(
                        l10n.incomingVehicleEta(eta.etaMinutes, eta.formattedArrivalTime),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _transportColor,
                        ),
                      ),
                    ],
                  ),
                );
              }
            }

            return ListTile(
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: stationIncident != null
                    ? Colors.orange.shade100
                    : _transportColor.withValues(alpha: 0.15),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    color: stationIncident != null
                        ? Colors.orange.shade900
                        : _transportColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (stationIncident != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: stationIncident.type.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            stationIncident.type.icon,
                            size: 11,
                            color: stationIncident.type.color,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            stationIncident.type.label(context),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: stationIncident.type.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: station != null
                  ? Text('${station.latitude}, ${station.longitude}')
                  : null,
              trailing: trailingWidget,
            );
          },
        );
      },
    );
  }

  Widget _buildIncidentsTab(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<ReportModel>> reportsAsync,
    List<ReportModel> lineReports,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return reportsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.scheduleLoadError)),
      data: (reports) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Status and Report CTA card
            Card(
              elevation: 0,
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      reports.isEmpty
                          ? Icons.check_circle_rounded
                          : Icons.warning_rounded,
                      color: reports.isEmpty
                          ? Colors.green.shade700
                          : Colors.orange.shade800,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reports.isEmpty
                                ? l10n.trafficFluid
                                : l10n.lineIncidentsActive(reports.length),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: reports.isEmpty
                                  ? Colors.green.shade800
                                  : Colors.orange.shade900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            reports.isEmpty
                                ? l10n.noIncidentsOnLine
                                : 'Signalé par les passagers en temps réel',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      key: const Key('report_incident_button'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () {
                        Navigator.of(context).pushNamed(Routes.createReport);
                      },
                      icon: const Icon(Icons.add_alert, size: 16),
                      label: Text(l10n.reportProblem),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Incident reports list or empty placeholder
            if (reports.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 64,
                        color: Colors.green.shade600,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.noIncidentsOnLine,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.trafficFluid,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Text(
                'Incidents en cours (${reports.length})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...reports.map((report) => ReportCard(report: report)),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSchedulesTab(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<dynamic>> schedulesAsync,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return schedulesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: Text(l10n.scheduleLoadError)),
      data: (allSchedules) {
        final lineSchedules =
            allSchedules.where((s) => s.lineId == widget.line.id).toList();

        if (lineSchedules.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.noSchedulesAvailable,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: lineSchedules.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final schedule = lineSchedules[index];
            return Card(
              elevation: 0.5,
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(Icons.access_time, color: colorScheme.onPrimaryContainer),
                ),
                title: Text(
                  '${l10n.departureTime}: ${schedule.departureTime}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${l10n.operatingDays}: ${schedule.days.join(', ')}',
                ),
              ),
            );
          },
        );
      },
    );
  }
}
