import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/favorite_provider.dart';
import '../../../core/providers/transport_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../favorites/domain/favorite_type.dart';
import '../domain/station_model.dart';
import '../domain/transport_type.dart';

class StationDetailsScreen extends ConsumerWidget {
  const StationDetailsScreen({super.key, required this.station});

  final StationModel station;

  IconData _iconForType(TransportType type) => switch (type) {
    TransportType.bus => Icons.directions_bus,
    TransportType.metro => Icons.subway,
    TransportType.train => Icons.train,
    TransportType.tgm => Icons.directions_railway,
    TransportType.other => Icons.commute,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final linesAsync = ref.watch(linesProvider);
    final favoritesAsync = ref.watch(userFavoritesProvider);
    final isFav =
        favoritesAsync.asData?.value.any(
          (f) => f.targetId == station.id && f.type.name == 'station',
        ) ??
        false;

    return Scaffold(
      appBar: AppBar(
        title: Text(station.name),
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
                ref
                    .read(favoriteServiceProvider)
                    .removeFavorite(
                      userId: userId,
                      targetId: station.id,
                      type: FavoriteType.station,
                    );
              } else {
                ref
                    .read(favoriteServiceProvider)
                    .addFavorite(
                      userId: userId,
                      targetId: station.id,
                      type: FavoriteType.station,
                    );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(
                      Icons.location_on,
                      color: colorScheme.onPrimaryContainer,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          station.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.coordinates}: ${station.latitude}, ${station.longitude}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(
                      station.isActive
                          ? l10n.activeStatus
                          : l10n.inactiveStatus,
                      style: TextStyle(
                        color: station.isActive
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                    backgroundColor: station.isActive
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Lines serving this station
          Text(
            l10n.linesServingStation,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          linesAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (_, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.linesLoadError),
              ),
            ),
            data: (lines) {
              final servingLines = lines
                  .where((l) => l.stationIds.contains(station.id))
                  .toList();

              if (servingLines.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.noLinesServingStation,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }

              return Card(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: servingLines.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final line = servingLines[index];
                    return ListTile(
                      leading: Icon(_iconForType(line.transportType)),
                      title: Text('${line.code} - ${line.name}'),
                      subtitle: Text(line.transportType.displayName),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
