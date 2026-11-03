import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/routes.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/favorite_provider.dart';
import '../../../core/providers/transport_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../transport/domain/transport_type.dart';
import '../domain/favorite_type.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final favoritesAsync = ref.watch(userFavoritesProvider);
    final linesAsync = ref.watch(linesProvider);
    final stationsAsync = ref.watch(stationsProvider);

    return favoritesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              Text(l10n.linesLoadError, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
      data: (favorites) {
        if (favorites.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_outline,
                    size: 56,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noFavorites,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        final lineFavIds = favorites
            .where((f) => f.type == FavoriteType.line)
            .map((f) => f.targetId)
            .toSet();

        final stationFavIds = favorites
            .where((f) => f.type == FavoriteType.station)
            .map((f) => f.targetId)
            .toSet();

        final userId = ref.read(authStateProvider).asData?.value?.uid;

        return linesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.linesLoadError)),
          data: (allLines) {
            final favLines = allLines
                .where((l) => lineFavIds.contains(l.id))
                .toList();

            return stationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(child: Text(l10n.stationsLoadError)),
              data: (allStations) {
                final favStations = allStations
                    .where((s) => stationFavIds.contains(s.id))
                    .toList();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (favLines.isNotEmpty) ...[
                      Text(
                        l10n.favoriteLines,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: favLines.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final line = favLines[index];
                            return ListTile(
                              leading: const Icon(Icons.directions_bus),
                              title: Text('${line.code} - ${line.name}'),
                              subtitle: Text(line.transportType.displayName),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.favorite,
                                  color: Colors.red,
                                ),
                                tooltip: l10n.removedFromFavorites,
                                onPressed: () {
                                  if (userId != null) {
                                    ref
                                        .read(favoriteServiceProvider)
                                        .removeFavorite(
                                          userId: userId,
                                          targetId: line.id,
                                          type: FavoriteType.line,
                                        );
                                  }
                                },
                              ),
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  Routes.lineDetails,
                                  arguments: line,
                                );
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (favStations.isNotEmpty) ...[
                      Text(
                        l10n.favoriteStations,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: favStations.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final station = favStations[index];
                            return ListTile(
                              leading: const Icon(Icons.location_on),
                              title: Text(station.name),
                              subtitle: Text(
                                '${station.latitude}, ${station.longitude}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.favorite,
                                  color: Colors.red,
                                ),
                                tooltip: l10n.removedFromFavorites,
                                onPressed: () {
                                  if (userId != null) {
                                    ref
                                        .read(favoriteServiceProvider)
                                        .removeFavorite(
                                          userId: userId,
                                          targetId: station.id,
                                          type: FavoriteType.station,
                                        );
                                  }
                                },
                              ),
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  Routes.stationDetails,
                                  arguments: station,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
