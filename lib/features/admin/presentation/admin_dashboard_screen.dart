import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/report_provider.dart';
import '../../../core/providers/schedule_provider.dart';
import '../../../core/providers/transport_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/user_model.dart';
import '../../reports/domain/report_model.dart';
import '../../schedules/domain/schedule_model.dart';
import '../../transport/domain/line_model.dart';

/// Admin Dashboard for moderating community schedule suggestions and incident reports.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final userRoleAsync = ref.watch(userRoleProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboard),
        centerTitle: true,
      ),
      body: userRoleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            l10n.scheduleLoadError,
            style: const TextStyle(color: Colors.red),
          ),
        ),
        data: (role) {
          if (role != UserRole.admin) {
            return _AccessDeniedView(l10n: l10n);
          }
          return const _AdminDashboardContent();
        },
      ),
    );
  }
}

class _AccessDeniedView extends StatelessWidget {
  const _AccessDeniedView({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.accessDenied,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back),
              label: Text(MaterialLocalizations.of(context).backButtonTooltip),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminDashboardContent extends ConsumerStatefulWidget {
  const _AdminDashboardContent();

  @override
  ConsumerState<_AdminDashboardContent> createState() =>
      _AdminDashboardContentState();
}

class _AdminDashboardContentState extends ConsumerState<_AdminDashboardContent>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final pendingSchedulesAsync = ref.watch(pendingSchedulesProvider);
    final reportsAsync = ref.watch(recentReportsProvider);
    final linesAsync = ref.watch(linesProvider);

    final pendingCount = pendingSchedulesAsync.asData?.value.length ?? 0;
    final reportsCount = reportsAsync.asData?.value.length ?? 0;
    final linesCount = linesAsync.asData?.value.length ?? 0;

    return Column(
      children: [
        // KPI / Quick Stats Strip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          child: Row(
            children: [
              Expanded(
                child: _KpiChip(
                  icon: Icons.pending_actions_rounded,
                  label: l10n.pendingSchedules,
                  count: pendingCount,
                  color: Colors.amber.shade800,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KpiChip(
                  icon: Icons.warning_amber_rounded,
                  label: l10n.reportsModeration,
                  count: reportsCount,
                  color: Colors.deepOrange.shade700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KpiChip(
                  icon: Icons.alt_route_rounded,
                  label: l10n.transportLines,
                  count: linesCount,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
        ),

        // Moderation Tabs
        TabBar(
          controller: _tabController,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
          indicatorColor: theme.colorScheme.primary,
          tabs: [
            Tab(
              icon: const Icon(Icons.schedule_rounded),
              text: '${l10n.pendingSchedules} ($pendingCount)',
            ),
            Tab(
              icon: const Icon(Icons.report_problem_outlined),
              text: '${l10n.reportsModeration} ($reportsCount)',
            ),
          ],
        ),

        // Tab Views
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _PendingSchedulesView(l10n: l10n),
              _ReportsModerationView(l10n: l10n),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiChip extends StatelessWidget {
  const _KpiChip({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const Spacer(),
              Text(
                '$count',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingSchedulesView extends ConsumerWidget {
  const _PendingSchedulesView({required this.l10n});

  final AppLocalizations l10n;

  String _dayName(int day) {
    return switch (day) {
      1 => l10n.monday,
      2 => l10n.tuesday,
      3 => l10n.wednesday,
      4 => l10n.thursday,
      5 => l10n.friday,
      6 => l10n.saturday,
      7 => l10n.sunday,
      _ => day.toString(),
    };
  }

  Future<void> _approve(
    BuildContext context,
    WidgetRef ref,
    ScheduleModel schedule,
  ) async {
    final currentUser = ref.read(currentUserProvider).asData?.value;
    final adminId = currentUser?.id ?? 'admin';

    try {
      await ref.read(scheduleServiceProvider).approveSchedule(
            scheduleId: schedule.id,
            adminId: adminId,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.scheduleApproved),
            backgroundColor: Colors.green.shade700,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _reject(
    BuildContext context,
    WidgetRef ref,
    ScheduleModel schedule,
  ) async {
    final currentUser = ref.read(currentUserProvider).asData?.value;
    final adminId = currentUser?.id ?? 'admin';

    try {
      await ref.read(scheduleServiceProvider).rejectSchedule(
            scheduleId: schedule.id,
            adminId: adminId,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.scheduleRejected),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedulesAsync = ref.watch(pendingSchedulesProvider);
    final linesAsync = ref.watch(linesProvider);

    return schedulesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.scheduleLoadError)),
      data: (schedules) {
        if (schedules.isEmpty) {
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
                    l10n.noPendingSchedules,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
          itemCount: schedules.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final schedule = schedules[index];
            final line = linesMap[schedule.lineId];
            final lineTitle = line != null
                ? '${line.code} • ${line.name}'
                : schedule.lineId;
            final daysText = schedule.days.map(_dayName).join(' • ');
            final submitter = schedule.submittedBy.isNotEmpty
                ? schedule.submittedBy
                : l10n.traveler;

            return Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: Colors.amber.shade300,
                  width: 1.2,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Line + Departure Time
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            lineTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(Icons.access_time_rounded, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              schedule.departureTime,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Days
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            daysText.isEmpty
                                ? l10n.operatingDays
                                : daysText,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Submitter
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.submittedBy(submitter),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                      ],
                    ),
                    const Divider(height: 22),

                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: Key('reject_schedule_${schedule.id}'),
                            onPressed: () => _reject(context, ref, schedule),
                            icon: const Icon(Icons.close, size: 18),
                            label: Text(l10n.reject),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                              side: BorderSide(color: Colors.red.shade400),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            key: Key('approve_schedule_${schedule.id}'),
                            onPressed: () => _approve(context, ref, schedule),
                            icon: const Icon(Icons.check, size: 18),
                            label: Text(l10n.approve),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ReportsModerationView extends ConsumerWidget {
  const _ReportsModerationView({required this.l10n});

  final AppLocalizations l10n;

  Future<void> _deleteReport(
    BuildContext context,
    WidgetRef ref,
    ReportModel report,
  ) async {
    try {
      await ref.read(reportServiceProvider).deleteReport(report.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reportDismissed)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(recentReportsProvider);
    final linesAsync = ref.watch(linesProvider);

    return reportsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.scheduleLoadError)),
      data: (reports) {
        if (reports.isEmpty) {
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
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
          itemCount: reports.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final report = reports[index];
            final line = linesMap[report.lineId];
            final lineTitle = line != null
                ? '${line.code} • ${line.name}'
                : report.lineId;
            final typeColor = report.type.color;

            return Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: typeColor.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Type badge + Line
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
                              Icon(report.type.icon, size: 16, color: typeColor),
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
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Description
                    Text(
                      report.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),

                    // Submitter and Community votes
                    Row(
                      children: [
                        Text(
                          l10n.submittedBy(report.authorName),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.thumb_up_alt_outlined,
                          size: 14,
                          color: Colors.green.shade700,
                        ),
                        const SizedBox(width: 2),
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
                        const SizedBox(width: 2),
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

                    // Delete / Dismiss Action
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        key: Key('delete_report_${report.id}'),
                        onPressed: () => _deleteReport(context, ref, report),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: Text(l10n.dismissReport),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red.shade700,
                          side: BorderSide(color: Colors.red.shade300),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
