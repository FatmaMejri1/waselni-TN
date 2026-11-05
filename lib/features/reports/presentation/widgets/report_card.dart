import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/report_provider.dart';
import '../../domain/report_model.dart';

class ReportCard extends ConsumerWidget {
  const ReportCard({super.key, required this.report});

  final ReportModel report;

  String _formatTimeAgo(BuildContext context, DateTime dateTime) {
    final l10n = AppLocalizations.of(context)!;
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return l10n.justNow;
    if (difference.inMinutes < 60) return l10n.minutesAgo(difference.inMinutes);
    if (difference.inHours < 24) return l10n.hoursAgo(difference.inHours);
    return '${dateTime.day}/${dateTime.month} '
        '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final userVoteAsync = ref.watch(userVoteProvider(report.id));
    final currentVote = userVoteAsync.asData?.value;
    final authUser = ref.watch(authStateProvider).asData?.value;

    final typeColor = report.type.color;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: typeColor.withValues(alpha: 0.3), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Type badge & relative time
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.12),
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
                          color: typeColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  _formatTimeAgo(context, report.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Line & Transport type
            Row(
              children: [
                const Icon(Icons.directions_bus, size: 18, color: Colors.blue),
                const SizedBox(width: 6),
                Text(
                  '${l10n.transport} ${report.lineId}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  ' • ${report.transportType.name.toUpperCase()}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            if (report.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(report.description, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 10),

            // Author & actions (confirm / contest)
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    report.authorName.isNotEmpty
                        ? report.authorName
                        : l10n.anonymousTraveler,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Spacer(),

                // Confirm button
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: authUser == null
                      ? null
                      : () {
                          ref.read(reportServiceProvider).voteReport(
                                reportId: report.id,
                                userId: authUser.uid,
                                isConfirm: true,
                              );
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: currentVote == 'confirm'
                          ? Colors.green.withValues(alpha: 0.15)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: currentVote == 'confirm'
                            ? Colors.green
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.thumb_up_alt_outlined,
                          size: 14,
                          color: currentVote == 'confirm'
                              ? Colors.green
                              : Colors.grey.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${report.confirmationCount}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: currentVote == 'confirm'
                                ? Colors.green
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Contest button
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: authUser == null
                      ? null
                      : () {
                          ref.read(reportServiceProvider).voteReport(
                                reportId: report.id,
                                userId: authUser.uid,
                                isConfirm: false,
                              );
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: currentVote == 'contest'
                          ? Colors.red.withValues(alpha: 0.15)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: currentVote == 'contest'
                            ? Colors.red
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.thumb_down_alt_outlined,
                          size: 14,
                          color: currentVote == 'contest'
                              ? Colors.red
                              : Colors.grey.shade700,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${report.contestationCount}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: currentVote == 'contest'
                                ? Colors.red
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
