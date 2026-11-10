import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/routes.dart';
import '../../../../core/providers/admin_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/report_provider.dart';
import '../../../../core/providers/schedule_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/user_model.dart';
import '../widgets/admin_stat_card.dart';

/// Professional Admin Dashboard for Waselni community moderation and oversight.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final userRoleAsync = ref.watch(userRoleProvider);

    return Scaffold(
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
          return const _AdminDashboardView();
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboard),
      ),
      body: Center(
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
      ),
    );
  }
}

class _AdminDashboardView extends ConsumerWidget {
  const _AdminDashboardView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final pendingSchedulesAsync = ref.watch(pendingSchedulesProvider);
    final reportsAsync = ref.watch(recentReportsProvider);
    final usersAsync = ref.watch(adminUsersProvider);
    final broadcastsAsync = ref.watch(adminBroadcastsProvider);

    final pendingCount = pendingSchedulesAsync.asData?.value.length ?? 0;
    final reportsCount = reportsAsync.asData?.value.length ?? 0;
    final usersCount = usersAsync.asData?.value.length ?? 0;
    final broadcastsCount = broadcastsAsync.asData?.value.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboard),
        centerTitle: false,
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.directions_bus_outlined, size: 16),
            label: Text(
              l10n.switchToPassenger,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // 1. Header Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurple.shade900,
                  Colors.indigo.shade800,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.shade900.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.shield_rounded,
                        size: 14,
                        color: Colors.amberAccent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.waselniAdmin,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.adminDashboard,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.welcomeAdministrator,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. KPI Cards Row
          Row(
            children: [
              Expanded(
                child: AdminStatCard(
                  title: l10n.pendingSchedules,
                  count: pendingCount,
                  subtitle: l10n.awaitingReview,
                  icon: Icons.access_time_rounded,
                  gradientColors: const [
                    Color(0xFFFF9900),
                    Color(0xFFFF5E3A),
                  ],
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      Routes.adminScheduleModeration,
                    );
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AdminStatCard(
                  title: l10n.reportsModeration,
                  count: reportsCount,
                  subtitle: l10n.requireAttention,
                  icon: Icons.warning_rounded,
                  gradientColors: const [
                    Color(0xFFE53935),
                    Color(0xFFE35D5B),
                  ],
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      Routes.adminIncidentModeration,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 3. Moderation Center Header
          Row(
            children: [
              Icon(
                Icons.dashboard_customize_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.moderationCenter,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4. Moderation Cards
          _ModerationNavCard(
            key: const Key('nav_schedule_moderation'),
            title: l10n.scheduleModeration,
            subtitle: l10n.scheduleModerationDesc,
            badgeText: l10n.itemsPendingCount(pendingCount),
            badgeColor: pendingCount > 0
                ? Colors.amber.shade900
                : Colors.grey.shade600,
            badgeBgColor: pendingCount > 0
                ? Colors.amber.shade50
                : Colors.grey.shade100,
            icon: Icons.calendar_month_rounded,
            iconColor: Colors.blue.shade700,
            iconBgColor: Colors.blue.shade50,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.adminScheduleModeration,
              );
            },
          ),
          const SizedBox(height: 12),

          _ModerationNavCard(
            key: const Key('nav_incident_moderation'),
            title: l10n.incidentModeration,
            subtitle: l10n.incidentModerationDesc,
            badgeText: l10n.itemsPendingCount(reportsCount),
            badgeColor: reportsCount > 0
                ? Colors.red.shade900
                : Colors.grey.shade600,
            badgeBgColor: reportsCount > 0
                ? Colors.red.shade50
                : Colors.grey.shade100,
            icon: Icons.report_problem_rounded,
            iconColor: Colors.red.shade700,
            iconBgColor: Colors.red.shade50,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.adminIncidentModeration,
              );
            },
          ),
          const SizedBox(height: 12),

          _ModerationNavCard(
            key: const Key('nav_user_management'),
            title: l10n.userManagement,
            subtitle: l10n.userManagementDesc,
            badgeText: l10n.usersCount(usersCount),
            badgeColor: Colors.teal.shade900,
            badgeBgColor: Colors.teal.shade50,
            icon: Icons.people_alt_rounded,
            iconColor: Colors.teal.shade700,
            iconBgColor: Colors.teal.shade50,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.adminUserManagement,
              );
            },
          ),
          const SizedBox(height: 12),

          _ModerationNavCard(
            key: const Key('nav_admin_notifications'),
            title: l10n.adminNotificationCenter,
            subtitle: l10n.adminNotificationCenterDesc,
            badgeText: l10n.notificationsBroadcastsCount(broadcastsCount),
            badgeColor: Colors.deepPurple.shade900,
            badgeBgColor: Colors.deepPurple.shade50,
            icon: Icons.campaign_rounded,
            iconColor: Colors.deepPurple.shade700,
            iconBgColor: Colors.deepPurple.shade50,
            onTap: () {
              Navigator.of(context).pushNamed(
                Routes.adminNotifications,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ModerationNavCard extends StatelessWidget {
  const _ModerationNavCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.badgeColor,
    required this.badgeBgColor,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badgeText;
  final Color badgeColor;
  final Color badgeBgColor;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBgColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(
                              color: badgeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
