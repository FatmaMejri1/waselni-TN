import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/transport_type.dart';
import '../../../core/constants/routes.dart';
import '../../../core/providers/transport_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/line_model.dart';

class TransportLinesScreen extends ConsumerStatefulWidget {
  const TransportLinesScreen({super.key, required this.transportType});

  final TransportType transportType;

  @override
  ConsumerState<TransportLinesScreen> createState() =>
      _TransportLinesScreenState();
}

class _TransportLinesScreenState extends ConsumerState<TransportLinesScreen> {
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final linesAsync = ref
        .watch(activeLinesProvider)
        .whenData(
          (lines) => lines
              .where((line) => line.transportType == widget.transportType)
              .toList(),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transportLines)),
      body: linesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _MessageView(
          icon: Icons.error_outline,
          message: l10n.linesLoadError,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(linesProvider),
        ),
        data: (allLines) {
          if (allLines.isEmpty) {
            return _MessageView(
              icon: Icons.directions_transit_outlined,
              message: l10n.noLinesAvailable,
            );
          }

          final q = _searchQuery.trim().toLowerCase();
          final filteredLines = q.isEmpty
              ? allLines
              : allLines.where((line) {
                  return line.name.toLowerCase().contains(q) ||
                      line.code.toLowerCase().contains(q) ||
                      line.description.toLowerCase().contains(q);
                }).toList();

          return Column(
            children: [
              // Quick Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchLinesHint,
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

              // Lines List or Empty Search Results
              Expanded(
                child: filteredLines.isEmpty
                    ? _MessageView(
                        icon: Icons.search_off_rounded,
                        message: l10n.noSearchResults(_searchQuery),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(linesProvider);
                          await ref.read(linesProvider.future);
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredLines.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _LineCard(line: filteredLines[index]);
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

class _LineCard extends StatelessWidget {
  const _LineCard({required this.line});

  final LineModel line;

  IconData get _transportIcon {
    switch (line.transportType) {
      case TransportType.bus:
        return Icons.directions_bus;
      case TransportType.metro:
        return Icons.subway;
      case TransportType.train:
        return Icons.train;
      case TransportType.tgm:
        return Icons.tram;
      case TransportType.other:
        return Icons.directions_transit;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(Routes.lineDetails, arguments: line);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  _transportIcon,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${line.transportType.displayName} • ${line.code}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (line.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(line.description, style: theme.textTheme.bodySmall),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      AppLocalizations.of(context)!
                          .stationsCount(line.stationIds.length),
                      style: theme.textTheme.labelMedium,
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
