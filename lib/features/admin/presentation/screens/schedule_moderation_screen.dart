import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/admin_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/schedule_provider.dart';
import '../../../../core/providers/transport_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../schedules/domain/schedule_model.dart';
import '../../../schedules/domain/schedule_status.dart';
import '../../../transport/domain/line_model.dart';
import '../widgets/moderation_action_dialog.dart';

enum _ScheduleFilter { all, pending, approved, rejected }

class ScheduleModerationScreen extends ConsumerStatefulWidget {
  const ScheduleModerationScreen({super.key});

  @override
  ConsumerState<ScheduleModerationScreen> createState() =>
      _ScheduleModerationScreenState();
}

class _ScheduleModerationScreenState
    extends ConsumerState<ScheduleModerationScreen> {
  _ScheduleFilter _selectedFilter = _ScheduleFilter.pending;

  String _dayName(AppLocalizations l10n, int day) {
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

  Future<void> _approve(ScheduleModel schedule) async {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = ref.read(currentUserProvider).asData?.value;
    final adminId = currentUser?.id ?? 'admin';

    try {
      await ref.read(scheduleServiceProvider).approveSchedule(
            scheduleId: schedule.id,
            adminId: adminId,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.scheduleApproved),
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

  Future<void> _reject(ScheduleModel schedule) async {
    final l10n = AppLocalizations.of(context)!;
    final reason = await ModerationActionDialog.show(
      context,
      title: l10n.rejectScheduleDialogTitle,
    );

    if (reason == null || !mounted) return;

    final currentUser = ref.read(currentUserProvider).asData?.value;
    final adminId = currentUser?.id ?? 'admin';

    try {
      await ref.read(scheduleServiceProvider).rejectSchedule(
            scheduleId: schedule.id,
            adminId: adminId,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.scheduleRejected),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final schedulesAsync = ref.watch(adminAllSchedulesProvider);
    final linesAsync = ref.watch(linesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scheduleModeration),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                FilterChip(
                  label: Text(l10n.pending),
                  selected: _selectedFilter == _ScheduleFilter.pending,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = _ScheduleFilter.pending);
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.all),
                  selected: _selectedFilter == _ScheduleFilter.all,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = _ScheduleFilter.all);
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.approved),
                  selected: _selectedFilter == _ScheduleFilter.approved,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = _ScheduleFilter.approved);
                    }
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.rejected),
                  selected: _selectedFilter == _ScheduleFilter.rejected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedFilter = _ScheduleFilter.rejected);
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Schedules List
          Expanded(
            child: schedulesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l10n.scheduleLoadError)),
              data: (allSchedules) {
                final filteredSchedules = allSchedules.where((s) {
                  return switch (_selectedFilter) {
                    _ScheduleFilter.all => true,
                    _ScheduleFilter.pending =>
                      s.status == ScheduleStatus.pending,
                    _ScheduleFilter.approved =>
                      s.status == ScheduleStatus.approved,
                    _ScheduleFilter.rejected =>
                      s.status == ScheduleStatus.rejected,
                  };
                }).toList();

                if (filteredSchedules.isEmpty) {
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
                  itemCount: filteredSchedules.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final schedule = filteredSchedules[index];
                    final line = linesMap[schedule.lineId];
                    final lineTitle = line != null
                        ? '${line.code} • ${line.name}'
                        : schedule.lineId;
                    final daysText =
                        schedule.days.map((d) => _dayName(l10n, d)).join(' • ');

                    final (statusColor, statusLabel) = switch (schedule.status) {
                      ScheduleStatus.pending => (
                          Colors.amber.shade800,
                          l10n.pending
                        ),
                      ScheduleStatus.approved => (
                          Colors.green.shade700,
                          l10n.approved
                        ),
                      ScheduleStatus.rejected => (
                          Colors.red.shade700,
                          l10n.rejected
                        ),
                    };

                    return Card(
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: statusColor.withValues(alpha: 0.4),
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
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme
                                        .primaryContainer
                                        .withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    lineTitle,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: theme
                                          .colorScheme
                                          .onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    statusLabel.toUpperCase(),
                                    style: TextStyle(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                const Icon(Icons.access_time_rounded, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  schedule.departureTime,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            Row(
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
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            Row(
                              children: [
                                const Icon(
                                  Icons.person_outline_rounded,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.submittedBy(schedule.submittedBy),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 22),

                            // Action buttons
                            Row(
                              children: [
                                if (schedule.status != ScheduleStatus.rejected)
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      key: Key('reject_btn_${schedule.id}'),
                                      onPressed: () => _reject(schedule),
                                      icon: const Icon(Icons.close, size: 18),
                                      label: Text(l10n.reject),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red.shade700,
                                        side: BorderSide(
                                          color: Colors.red.shade400,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (schedule.status != ScheduleStatus.rejected &&
                                    schedule.status != ScheduleStatus.approved)
                                  const SizedBox(width: 12),
                                if (schedule.status != ScheduleStatus.approved)
                                  Expanded(
                                    child: FilledButton.icon(
                                      key: Key('approve_btn_${schedule.id}'),
                                      onPressed: () => _approve(schedule),
                                      icon: const Icon(Icons.check, size: 18),
                                      label: Text(l10n.approve),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.green.shade700,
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
            ),
          ),
        ],
      ),
    );
  }
}

