import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/admin_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/report_provider.dart';
import '../../../../core/providers/transport_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../reports/domain/report_model.dart';
import '../../../reports/domain/report_type.dart';
import '../../../transport/domain/line_model.dart';

class IncidentModerationScreen extends ConsumerStatefulWidget {
  const IncidentModerationScreen({super.key});

  @override
  ConsumerState<IncidentModerationScreen> createState() =>
      _IncidentModerationScreenState();
}

class _IncidentModerationScreenState
    extends ConsumerState<IncidentModerationScreen> {
  ReportType? _selectedTypeFilter;

  Future<void> _approveReport(ReportModel report) async {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = ref.read(currentUserProvider).asData?.value;
    final adminId = currentUser?.id ?? 'admin';

    try {
      await ref.read(reportServiceProvider).approveReport(
            reportId: report.id,
            adminId: adminId,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.approved} - Notifications envoyées aux favoris'),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _rejectReport(ReportModel report) async {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = ref.read(currentUserProvider).asData?.value;
    final adminId = currentUser?.id ?? 'admin';

    try {
      await ref.read(reportServiceProvider).rejectReport(
            reportId: report.id,
            adminId: adminId,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.rejected),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _deleteReport(ReportModel report) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.dismissReport),
        content: Text(report.description),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.dismissReport),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref.read(reportServiceProvider).deleteReport(report.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reportDismissed)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final reportsAsync = ref.watch(adminAllReportsProvider);
    final linesAsync = ref.watch(linesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.incidentModeration),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter Chips by ReportType
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                FilterChip(
                  label: Text(l10n.all),
                  selected: _selectedTypeFilter == null,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedTypeFilter = null);
                    }
                  },
                ),
                ...ReportType.values.map((type) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      avatar: Icon(type.icon, size: 16, color: type.color),
                      label: Text(type.label(context)),
                      selected: _selectedTypeFilter == type,
                      onSelected: (selected) {
                        setState(() {
                          _selectedTypeFilter = selected ? type : null;
                        });
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          const Divider(height: 1),

          // Reports List
          Expanded(
            child: reportsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l10n.scheduleLoadError)),
              data: (allReports) {
                final filtered = _selectedTypeFilter == null
                    ? allReports
                    : allReports
                        .where((r) => r.type == _selectedTypeFilter)
                        .toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 56,
                            color: Colors.green.shade600,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noReportsToModerate,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final linesData = linesAsync.asData?.value;
                final linesMap = linesData != null
                    ? {for (final l in linesData) l.id: l}
                    : <String, LineModel>{};

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final report = filtered[index];
                    final line = linesMap[report.lineId];
                    final lineTitle = line != null
                        ? '${line.code} • ${line.name}'
                        : report.lineId;
                    final typeColor = report.type.color;

                    return Card(
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: typeColor.withValues(alpha: 0.35),
                          width: 1.2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: typeColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(report.type.icon,
                                          size: 16, color: typeColor),
                                      const SizedBox(width: 6),
                                      Text(
                                        report.type.label(context),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: typeColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    lineTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (report.status == 'approved'
                                            ? Colors.green
                                            : report.status == 'rejected'
                                                ? Colors.red
                                                : Colors.amber)
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    (report.status == 'approved'
                                            ? l10n.approved
                                            : report.status == 'rejected'
                                                ? l10n.rejected
                                                : l10n.pending)
                                        .toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: report.status == 'approved'
                                          ? Colors.green.shade800
                                          : report.status == 'rejected'
                                              ? Colors.red.shade800
                                              : Colors.amber.shade900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            Text(
                              report.description,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.submittedBy(report.authorName),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.thumb_up_alt_outlined,
                                  size: 14,
                                  color: Colors.green.shade700,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${report.confirmationCount}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.thumb_down_alt_outlined,
                                  size: 14,
                                  color: Colors.red.shade700,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${report.contestationCount}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),

                            SizedBox(
                              width: double.infinity,
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    key: Key('dismiss_report_${report.id}'),
                                    onPressed: () => _deleteReport(report),
                                    icon: const Icon(Icons.delete_outline, size: 16),
                                    label: Text(l10n.dismissReport),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red.shade700,
                                      side: BorderSide(color: Colors.red.shade300),
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      if (report.status != 'rejected')
                                        OutlinedButton(
                                          key: Key('reject_report_${report.id}'),
                                          onPressed: () => _rejectReport(report),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.red.shade700,
                                            side: BorderSide(color: Colors.red.shade300),
                                          ),
                                          child: Text(l10n.reject),
                                        ),
                                      if (report.status != 'approved')
                                        FilledButton.icon(
                                          key: Key('approve_report_${report.id}'),
                                          onPressed: () => _approveReport(report),
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Colors.green.shade700,
                                          ),
                                          icon: const Icon(Icons.check, size: 16),
                                          label: Text(l10n.approve),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

