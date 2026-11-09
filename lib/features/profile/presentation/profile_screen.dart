import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/routes.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/avatar_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/user_model.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isSavingName = false;
  bool _isSigningOut = false;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_l10n.logout),
        content: Text(_l10n.confirmSignOut),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(_l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(_l10n.logout),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isSigningOut = true);

    try {
      await ref.read(authServiceProvider).signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_l10n.signOutError)));
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  Future<void> _showEditNameDialog(String currentName) async {
    final controller = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_l10n.editName),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: _l10n.accountInformation,
              prefixIcon: const Icon(Icons.person_outline),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Name cannot be empty';
              }
              if (value.trim().length < 2) {
                return 'Name must be at least 2 characters';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(_l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                Navigator.of(ctx).pop(controller.text.trim());
              }
            },
            child: Text(_l10n.save),
          ),
        ],
      ),
    );

    if (newName == null || newName == currentName || !mounted) return;

    setState(() => _isSavingName = true);

    try {
      await ref.read(authServiceProvider).updateDisplayName(newName);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_l10n.nameUpdated)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingName = false);
      }
    }
  }

  void _showAvatarPicker() {
    final currentAvatarId = ref.read(avatarProvider);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _l10n.chooseAvatar,
                style: Theme.of(ctx).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: TravelerAvatar.presets.map((avatar) {
                  final isSelected = avatar.id == currentAvatarId;
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      ref.read(avatarProvider.notifier).setAvatar(avatar.id);
                      Navigator.of(ctx).pop();
                    },
                    child: Container(
                      width: 95,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: avatar.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? avatar.color : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: avatar.color,
                            child: Icon(
                              avatar.icon,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            avatar.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? avatar.color
                                  : Theme.of(ctx).textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentUserAsync = ref.watch(currentUserProvider);
    final avatarId = ref.watch(avatarProvider);
    final currentAvatar = TravelerAvatar.getById(avatarId);
    final currentLocale = ref.watch(localeProvider);
    final currentThemeMode = ref.watch(themeProvider);

    return currentUserAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(_l10n.scheduleLoadError)),
      data: (user) {
        final displayName = user?.displayName.trim().isNotEmpty == true
            ? user!.displayName
            : _l10n.traveler;
        final email = user?.email.isNotEmpty == true ? user!.email : '—';
        final isAdmin = user?.role == UserRole.admin;
        final roleLabel = isAdmin ? _l10n.admin : _l10n.passenger;

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            // 1. Avatar and User Header
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: currentAvatar.color,
                        child: Icon(
                          currentAvatar.icon,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Material(
                          color: colorScheme.primary,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _showAvatarPicker,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.camera_alt,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        tooltip: _l10n.editName,
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: _isSavingName
                            ? null
                            : () => _showEditNameDialog(displayName),
                      ),
                    ],
                  ),
                  Text(
                    email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      Chip(
                        avatar: Icon(
                          isAdmin
                              ? Icons.admin_panel_settings
                              : Icons.directions_bus,
                          size: 16,
                          color: isAdmin
                              ? Colors.deepPurple.shade800
                              : Colors.teal.shade800,
                        ),
                        label: Text(
                          roleLabel,
                          style: TextStyle(
                            color: isAdmin
                                ? Colors.deepPurple.shade800
                                : Colors.teal.shade800,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: isAdmin
                            ? Colors.deepPurple.shade50
                            : Colors.teal.shade50,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Admin Dashboard access tile (if admin)
            if (isAdmin) ...[
              Card(
                color: Colors.deepPurple.shade50,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.deepPurple.shade200),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple.shade700,
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    _l10n.adminDashboard,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade900,
                    ),
                  ),
                  subtitle: Text(
                    _l10n.adminDashboardSubtitle,
                    style: TextStyle(
                      color: Colors.deepPurple.shade700,
                      fontSize: 12,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.deepPurple,
                  ),
                  onTap: () {
                    Navigator.of(context).pushNamed(Routes.adminDashboard);
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 2. Personal Information Card
            Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _l10n.accountInformation,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.badge_outlined),
                      title: Text(displayName),
                      subtitle: Text(_l10n.accountInformation),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: _isSavingName
                            ? null
                            : () => _showEditNameDialog(displayName),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.email_outlined),
                      title: Text(email),
                      subtitle: Text(_l10n.email),
                      trailing: const Icon(Icons.lock_outline, size: 18),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.face_outlined),
                      title: Text(currentAvatar.title),
                      subtitle: Text(_l10n.chooseAvatar),
                      trailing: TextButton(
                        onPressed: _showAvatarPicker,
                        child: Text(_l10n.editName),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Preferences Card (Language & Theme)
            Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Préférences',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.language_outlined),
                      title: Text(_l10n.chooseLanguage),
                      subtitle: Text(switch (currentLocale.languageCode) {
                        'fr' => _l10n.french,
                        'ar' => _l10n.arabic,
                        _ => _l10n.english,
                      }),
                      trailing: DropdownButton<String>(
                        value: currentLocale.languageCode,
                        underline: const SizedBox(),
                        items: [
                          DropdownMenuItem(
                            value: 'fr',
                            child: Text(_l10n.french),
                          ),
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(_l10n.english),
                          ),
                          DropdownMenuItem(
                            value: 'ar',
                            child: Text(_l10n.arabic),
                          ),
                        ],
                        onChanged: (lang) {
                          if (lang != null) {
                            ref
                                .read(localeProvider.notifier)
                                .setLocale(Locale(lang));
                          }
                        },
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        currentThemeMode == ThemeMode.dark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                      ),
                      title: Text(_l10n.theme),
                      subtitle: Text(
                        currentThemeMode == ThemeMode.dark
                            ? 'Mode sombre'
                            : currentThemeMode == ThemeMode.light
                            ? 'Mode clair'
                            : 'Système',
                      ),
                      trailing: Switch(
                        value: currentThemeMode == ThemeMode.dark,
                        onChanged: (isDark) {
                          ref
                              .read(themeProvider.notifier)
                              .setTheme(
                                isDark ? ThemeMode.dark : ThemeMode.light,
                              );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 4. Sign out button
            OutlinedButton.icon(
              onPressed: _isSigningOut ? null : _signOut,
              icon: const Icon(Icons.logout),
              label: Text(_isSigningOut ? _l10n.signingOut : _l10n.logout),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}
