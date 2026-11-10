import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/admin_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/user_model.dart';

enum _UserRoleFilter { all, passenger, admin, inactive }

class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() =>
      _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  _UserRoleFilter _selectedFilter = _UserRoleFilter.all;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleStatus(UserModel user) async {
    final l10n = AppLocalizations.of(context)!;
    final willActivate = !user.isActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(willActivate ? l10n.activateAccount : l10n.deactivateAccount),
        content: Text(
          willActivate
              ? 'Voulez-vous réactiver le compte de ${user.displayName} ?'
              : 'Voulez-vous désactiver le compte de ${user.displayName} ? Cet utilisateur ne pourra plus se connecter.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: willActivate ? Colors.green.shade700 : Colors.red,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(willActivate ? l10n.activateAccount : l10n.deactivateAccount),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ref.read(adminServiceProvider).toggleUserActiveStatus(
            userId: user.id,
            isActive: willActivate,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.userStatusUpdated)),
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
    final colorScheme = theme.colorScheme;
    final usersAsync = ref.watch(adminUsersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.userManagement),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchUsersHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
            ),
          ),

          // Role & Status Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                FilterChip(
                  label: Text(l10n.all),
                  selected: _selectedFilter == _UserRoleFilter.all,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedFilter = _UserRoleFilter.all);
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.passenger),
                  selected: _selectedFilter == _UserRoleFilter.passenger,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedFilter = _UserRoleFilter.passenger);
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.admin),
                  selected: _selectedFilter == _UserRoleFilter.admin,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedFilter = _UserRoleFilter.admin);
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.inactive),
                  selected: _selectedFilter == _UserRoleFilter.inactive,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedFilter = _UserRoleFilter.inactive);
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Users list
          Expanded(
            child: usersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l10n.scheduleLoadError)),
              data: (users) {
                final filtered = users.where((u) {
                  final matchesFilter = switch (_selectedFilter) {
                    _UserRoleFilter.all => true,
                    _UserRoleFilter.passenger => u.role == UserRole.passenger,
                    _UserRoleFilter.admin => u.role == UserRole.admin,
                    _UserRoleFilter.inactive => !u.isActive,
                  };

                  final matchesQuery = _searchQuery.isEmpty ||
                      u.displayName.toLowerCase().contains(_searchQuery) ||
                      u.email.toLowerCase().contains(_searchQuery);

                  return matchesFilter && matchesQuery;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.people_outline_rounded,
                            size: 56,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _searchQuery.isEmpty
                                ? l10n.noSearchResults('')
                                : l10n.noSearchResults(_searchQuery),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final user = filtered[index];
                    final isAdmin = user.role == UserRole.admin;

                    return Card(
                      elevation: 0,
                      color: colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: user.isActive
                              ? colorScheme.outlineVariant.withValues(alpha: 0.6)
                              : colorScheme.error.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: isAdmin
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              child: Text(
                                user.displayName.isNotEmpty
                                    ? user.displayName.substring(0, 1).toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isAdmin
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          user.displayName.isNotEmpty
                                              ? user.displayName
                                              : l10n.traveler,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(fontWeight: FontWeight.bold),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isAdmin
                                              ? colorScheme.primaryContainer
                                              : colorScheme.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          isAdmin ? l10n.admin : l10n.passenger,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: isAdmin
                                                ? colorScheme.onPrimaryContainer
                                                : colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: Colors.amber.shade700,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${user.reputation} pts',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.amber.shade900,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: user.isActive
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        user.isActive ? l10n.active : l10n.inactive,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: user.isActive
                                              ? Colors.green.shade800
                                              : Colors.red.shade800,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Toggle activation button
                            IconButton(
                              key: Key('toggle_user_${user.id}'),
                              tooltip: user.isActive
                                  ? l10n.deactivateAccount
                                  : l10n.activateAccount,
                              icon: Icon(
                                user.isActive
                                    ? Icons.block_rounded
                                    : Icons.check_circle_outline_rounded,
                                color: user.isActive
                                    ? Colors.red.shade600
                                    : Colors.green.shade700,
                              ),
                              onPressed: () => _toggleStatus(user),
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

