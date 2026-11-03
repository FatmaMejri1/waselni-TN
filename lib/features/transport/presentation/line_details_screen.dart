import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/favorite_provider.dart';
import '../../../core/providers/schedule_provider.dart';
import '../../../core/providers/transport_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../favorites/domain/favorite_type.dart';
import '../domain/line_model.dart';
import '../domain/transport_type.dart';

class LineDetailsScreen extends ConsumerWidget {
  const LineDetailsScreen({super.key, required this.line});

  final LineModel line;

  IconData get _transportIcon => switch (line.transportType) {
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

    final stationsAsync = ref.watch(stationsProvider);
    final schedulesAsync = ref.watch(approvedSchedulesProvider);
    final favoritesAsync = ref.watch(userFavoritesProvider);
    final isFav =
        favoritesAsync.asData?.value.any(
          (f) => f.targetId == line.id && f.type.name == 'line',
        ) ??
        false;

    return Scaffold(
      appBar: AppBar(
        title: Text(line.name),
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
                      targetId: line.id,
                      type: FavoriteType.line,
                    );
              } else {
                ref
                    .read(favoriteServiceProvider)
                    .addFavorite(
                      userId: userId,
                      targetId: line.id,
                      type: FavoriteType.line,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: colorScheme.primaryContainer,
                        child: Icon(
                          _transportIcon,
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
                              line.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${line.transportType.displayName} • ${line.code}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(
                          line.isActive
                              ? l10n.activeStatus
                              : l10n.inactiveStatus,
                          style: TextStyle(
                            color: line.isActive
                                ? Colors.green.shade800
                                : Colors.red.shade800,
                          ),
                        ),
                        backgroundColor: line.isActive
                            ? Colors.green.shade50
                            : Colors.red.shade50,
                      ),
                    ],
                  ),
                  if (line.description.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(line.description, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Stations Section
          Text(
            l10n.stationsOnLine,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (line.stationIds.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.noStationsOnLine,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            stationsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.stationsLoadError),
                ),
              ),
              data: (stations) {
                final stationMap = {for (final s in stations) s.id: s};

                return Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: line.stationIds.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final stationId = line.stationIds[index];
                      final station = stationMap[stationId];
                      final title = station?.name ?? stationId;

                      return ListTile(
                        leading: CircleAvatar(
                          radius: 14,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        title: Text(title),
                        subtitle: station != null
                            ? Text('${station.latitude}, ${station.longitude}')
                            : null,
                      );
                    },
                  ),
                );
              },
            ),
          const SizedBox(height: 20),

          // Schedules Section
          Text(
            l10n.transportSchedules,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          schedulesAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (_, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.scheduleLoadError),
              ),
            ),
            data: (allSchedules) {
              final lineSchedules = allSchedules
                  .where((s) => s.lineId == line.id)
                  .toList();

              if (lineSchedules.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.noSchedulesAvailable,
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
                  itemCount: lineSchedules.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final schedule = lineSchedules[index];
                    return ListTile(
                      leading: const Icon(Icons.access_time),
                      title: Text(
                        '${l10n.departureTime}: ${schedule.departureTime}',
                      ),
                      subtitle: Text(
                        '${l10n.operatingDays}: ${schedule.days.join(', ')}',
                      ),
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
