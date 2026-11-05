import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/transport_provider.dart';
import '../../../core/providers/weather_provider.dart';
import '../../../features/transport/domain/station_model.dart';
import '../data/weather_service.dart';

/// Full-screen interactive map of all transport stations.
/// Tapping a marker shows a bottom sheet with station info + live weather.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _mapController = MapController();

  /// Tunisia center — Tunis
  static const _initialCenter = LatLng(36.8065, 10.1815);
  static const _initialZoom = 10.0;

  @override
  Widget build(BuildContext context) {
    final stationsAsync = ref.watch(activeStationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte des stations'),
        actions: [
          IconButton(
            tooltip: 'Recentrer sur Tunis',
            icon: const Icon(Icons.my_location),
            onPressed: () {
              _mapController.move(_initialCenter, _initialZoom);
            },
          ),
        ],
      ),
      body: stationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (stations) => _buildMap(stations),
      ),
    );
  }

  Widget _buildMap(List<StationModel> stations) {
    final markers = stations
        .where((s) => s.latitude != 0 && s.longitude != 0)
        .map((station) => _buildMarker(station))
        .toList();

    return FlutterMap(
      mapController: _mapController,
      options: const MapOptions(
        initialCenter: _initialCenter,
        initialZoom: _initialZoom,
        minZoom: 6,
        maxZoom: 18,
      ),
      children: [
        // OpenStreetMap tile layer — free, no API key
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.waselni.app',
          maxZoom: 19,
        ),
        MarkerLayer(markers: markers),
        // OSM attribution (required by OSM usage policy)
        const RichAttributionWidget(
          attributions: [
            TextSourceAttribution('OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }

  Marker _buildMarker(StationModel station) {
    return Marker(
      point: LatLng(station.latitude, station.longitude),
      width: 44,
      height: 44,
      child: GestureDetector(
        onTap: () => _showStationSheet(station),
        child: Tooltip(
          message: station.name,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }

  void _showStationSheet(StationModel station) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _StationWeatherSheet(station: station),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet: station info + Open-Meteo weather
// ---------------------------------------------------------------------------

class _StationWeatherSheet extends ConsumerWidget {
  const _StationWeatherSheet({required this.station});

  final StationModel station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(
      weatherProvider((lat: station.latitude, lng: station.longitude)),
    );
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Station name
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                color: theme.colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  station.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // Coordinates
          Padding(
            padding: const EdgeInsets.only(left: 38, top: 4),
            child: Text(
              '${station.latitude.toStringAsFixed(4)}°N, '
              '${station.longitude.toStringAsFixed(4)}°E',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ),

          const Divider(height: 28),

          // Weather section
          Text(
            '🌡️  Météo actuelle',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          weatherAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (e, _) => _WeatherError(message: e.toString()),
            data: (weather) => _WeatherCard(weather: weather),
          ),
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({required this.weather});

  final WeatherData weather;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(
            weather.emoji,
            style: const TextStyle(fontSize: 44),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperature.toStringAsFixed(1)} °C',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  weather.description,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.air, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${weather.windSpeed.toStringAsFixed(1)} km/h',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Open-Meteo',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeatherError extends StatelessWidget {
  const _WeatherError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, color: Colors.red.shade400),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Météo indisponible (vérifiez votre connexion)',
              style: TextStyle(color: Colors.red.shade700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
