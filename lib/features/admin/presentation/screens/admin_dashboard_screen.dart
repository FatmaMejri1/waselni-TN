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
/// Uses the unified Waselni Material 3 colorScheme so it harmonizes perfectly with the rest of the app.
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
    final colorScheme = theme.colorScheme;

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
              foregroundColor: colorScheme.primary,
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
          // 1. Header Banner (unified with HomeScreen design)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.shield_rounded,
                              size: 14,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.waselniAdmin,
                              style: TextStyle(
                                color: colorScheme.primary,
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
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.welcomeAdministrator,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 52,
                  color: colorScheme.primary.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. KPI Cards Row (unified Material 3 cards)
          Row(
            children: [
              Expanded(
                child: AdminStatCard(
                  title: l10n.pendingSchedules,
                  count: pendingCount,
                  subtitle: l10n.awaitingReview,
                  icon: Icons.access_time_rounded,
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
                color: colorScheme.primary,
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

          // 4. Moderation Cards (unified styling)
          _ModerationNavCard(
            key: const Key('nav_schedule_moderation'),
            title: l10n.scheduleModeration,
            subtitle: l10n.scheduleModerationDesc,
            badgeText: l10n.itemsPendingCount(pendingCount),
            hasActiveItems: pendingCount > 0,
            icon: Icons.calendar_month_rounded,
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
            hasActiveItems: reportsCount > 0,
            icon: Icons.report_problem_rounded,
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
            hasActiveItems: usersCount > 0,
            icon: Icons.people_alt_rounded,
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
            hasActiveItems: broadcastsCount > 0,
            icon: Icons.campaign_rounded,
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
    required this.icon,
    required this.onTap,
    this.hasActiveItems = false,
  });

  final String title;
  final String subtitle;
  final String badgeText;
  final IconData icon;
  final VoidCallback onTap;
  final bool hasActiveItems;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final badgeBgColor = hasActiveItems
        ? colorScheme.primaryContainer
        : colorScheme.surfaceContainerHighest;
    final badgeColor = hasActiveItems
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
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
                  color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colorScheme.primary, size: 22),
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
                              color: colorScheme.onSurface,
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
                        color: colorScheme.onSurfaceVariant,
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
                color: colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
