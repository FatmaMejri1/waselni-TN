import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/routes.dart';
import '../../../core/providers/transport_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/station_model.dart';

class TransportStationsScreen extends ConsumerStatefulWidget {
  const TransportStationsScreen({super.key});

  @override
  ConsumerState<TransportStationsScreen> createState() =>
      _TransportStationsScreenState();
}

class _TransportStationsScreenState
    extends ConsumerState<TransportStationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final stationsAsync = ref.watch(activeStationsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transportStations)),
      body: stationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _MessageView(
          icon: Icons.error_outline,
          message: l10n.stationsLoadError,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(stationsProvider),
        ),
        data: (allStations) {
          if (allStations.isEmpty) {
            return _MessageView(
              icon: Icons.location_off_outlined,
              message: l10n.noStationsAvailable,
            );
          }

          final q = _searchQuery.trim().toLowerCase();
          final filteredStations = q.isEmpty
              ? allStations
              : allStations.where((station) {
                  return station.name.toLowerCase().contains(q);
                }).toList();

          return Column(
            children: [
              // Quick Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchStationsHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: l10n.clearSearch,
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),

              // Stations List or Empty Search Results
              Expanded(
                child: filteredStations.isEmpty
                    ? _MessageView(
                        icon: Icons.search_off_rounded,
                        message: l10n.noSearchResults(_searchQuery),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(stationsProvider);
                          await ref.read(stationsProvider.future);
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredStations.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _StationCard(
                              station: filteredStations[index],
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  const _StationCard({required this.station});

  final StationModel station;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context)
              .pushNamed(Routes.stationDetails, arguments: station);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.location_on_outlined,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(station.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.coordinates}:',
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${station.latitude}, ${station.longitude}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
