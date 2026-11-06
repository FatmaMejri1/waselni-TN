import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/live_tracking_provider.dart';
import '../../../core/providers/transport_provider.dart';
import '../../../features/transport/domain/transport_type.dart';
import 'widgets/vehicle_info_sheet.dart';
import 'widgets/vehicle_marker.dart';

/// Interactive map showing real-time GPS positions of public transport vehicles.
class LiveTrackingScreen extends ConsumerStatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  ConsumerState<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends ConsumerState<LiveTrackingScreen> {
  final MapController _mapController = MapController();
  static const LatLng _tunisCenter = LatLng(36.8065, 10.1815);
  static const double _initialZoom = 12.0;

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(liveVehiclesProvider);
    final stationsAsync = ref.watch(activeStationsProvider);
    final currentFilter = ref.watch(selectedTransportFilterProvider);
    final selectedVehicle = ref.watch(selectedVehicleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation & GPS en direct'),
        actions: [
          IconButton(
            tooltip: 'Recentrer sur Tunis',
            icon: const Icon(Icons.my_location_rounded),
            onPressed: () {
              _mapController.move(_tunisCenter, _initialZoom);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. Interactive Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _tunisCenter,
              initialZoom: _initialZoom,
              minZoom: 6,
              maxZoom: 18,
              onTap: (_, __) {
                if (selectedVehicle != null) {
                  ref.read(selectedVehicleProvider.notifier).select(null);
                }
              },
            ),
            children: [
              // OpenStreetMap Tile Layer
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.waselni.app',
                maxZoom: 19,
              ),

              // Station dots (subtle context)
              if (stationsAsync.hasValue)
                MarkerLayer(
                  markers: stationsAsync.value!
                      .where((s) => s.latitude != 0 && s.longitude != 0)
                      .map(
                        (station) => Marker(
                          point: LatLng(station.latitude, station.longitude),
                          width: 14,
                          height: 14,
                          child: Tooltip(
                            message: 'Station : ${station.name}',
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blueGrey.shade400,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),

              // Real-time Vehicle Markers Layer
              if (vehiclesAsync.hasValue)
                MarkerLayer(
                  markers: vehiclesAsync.value!.map((vehicle) {
                    final isSelected = selectedVehicle?.id == vehicle.id;
                    return Marker(
                      point: LatLng(vehicle.latitude, vehicle.longitude),
                      width: 56,
                      height: 72,
                      child: VehicleMarker(
                        vehicle: vehicle,
                        isSelected: isSelected,
                        onTap: () {
                          ref.read(selectedVehicleProvider.notifier).select(vehicle);
                          _mapController.move(
                            LatLng(vehicle.latitude, vehicle.longitude),
                            14.0,
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),

              // OSM Attribution
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          // 2. Transport Type Filter Chips (Top Bar)
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    label: 'Tous',
                    icon: Icons.all_inclusive_rounded,
                    isSelected: currentFilter == null,
                    onSelected: () {
                      ref.read(selectedTransportFilterProvider.notifier).setFilter(null);
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Bus',
                    icon: Icons.directions_bus_rounded,
                    isSelected: currentFilter == TransportType.bus,
                    onSelected: () {
                      ref.read(selectedTransportFilterProvider.notifier).setFilter(
                            TransportType.bus,
                          );
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Métro',
                    icon: Icons.tram_rounded,
                    isSelected: currentFilter == TransportType.metro,
                    onSelected: () {
                      ref.read(selectedTransportFilterProvider.notifier).setFilter(
                            TransportType.metro,
                          );
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'Train',
                    icon: Icons.train_rounded,
                    isSelected: currentFilter == TransportType.train,
                    onSelected: () {
                      ref.read(selectedTransportFilterProvider.notifier).setFilter(
                            TransportType.train,
                          );
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: 'TGM',
                    icon: Icons.directions_railway_rounded,
                    isSelected: currentFilter == TransportType.tgm,
                    onSelected: () {
                      ref.read(selectedTransportFilterProvider.notifier).setFilter(
                            TransportType.tgm,
                          );
                    },
                  ),
                ],
              ),
            ),
          ),

          // 3. Live Indicator Badge (Upper right)
          Positioned(
            bottom: selectedVehicle != null ? 240 : 20,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    vehiclesAsync.hasValue
                        ? '${vehiclesAsync.value!.length} véhicules en direct'
                        : 'Recherche GPS...',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Interactive Vehicle Bottom Card
          if (selectedVehicle != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VehicleInfoSheet(
                vehicle: selectedVehicle,
                onClose: () {
                  ref.read(selectedVehicleProvider.notifier).select(null);
                },
                onCenterOnVehicle: () {
                  _mapController.move(
                    LatLng(selectedVehicle.latitude, selectedVehicle.longitude),
                    15.0,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return FilterChip(
      avatar: Icon(
        icon,
        size: 16,
        color: isSelected ? Colors.white : Colors.black87,
      ),
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      backgroundColor: Colors.white,
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      elevation: 3,
      pressElevation: 5,
    );
  }
}

