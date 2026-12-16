import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../transport/domain/transport_type.dart';
import '../../ads/data/interstitial_ad_service.dart';
import '../../ads/presentation/widgets/banner_ad_widget.dart';
import '../../../core/constants/routes.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/providers/report_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/user_model.dart';
import '../../favorites/presentation/favorites_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../reports/presentation/widgets/report_card.dart';
import '../../schedules/presentation/schedules_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  bool _isSigningOut = false;
  bool _isBannerVisible = true;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    InterstitialAdService.instance.loadAd();
  }

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);

    try {
      await ref.read(authServiceProvider).signOut();

      if (!mounted) return;

      Navigator.of(context)
          .pushNamedAndRemoveUntil(Routes.login, (route) => false);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.signOutError)));
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  Future<void> _changeLanguage(String languageCode) async {
    await ref.read(localeProvider.notifier).setLocale(Locale(languageCode));

    if (!mounted) return;

    final languageName = switch (languageCode) {
      'en' => _l10n.english,
      'fr' => _l10n.french,
      'ar' => _l10n.arabic,
      _ => languageCode,
    };

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$languageName selected')));
  }

  void _openTransportLines(TransportType transportType) {
    Navigator.of(context)
        .pushNamed(Routes.transportLines, arguments: transportType);
  }

  void _openTransportStations() {
    Navigator.of(context).pushNamed(Routes.transportStations);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    return currentUser.when(
      data: (user) {
        final displayName = user?.displayName.trim();
        final greetingName = displayName != null && displayName.isNotEmpty
            ? displayName
            : _l10n.traveler;

        return _buildHomeContent(user, greetingName);
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) =>
          Scaffold(body: Center(child: Text(_l10n.signOutError))),
    );
  }

  Widget _buildHomeContent(UserModel? user, String greetingName) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.directions_bus_rounded),
            const SizedBox(width: 8),
            Text(_l10n.appTitle),
          ],
        ),
        actions: [
          IconButton(
            tooltip: ref.watch(themeProvider) == ThemeMode.dark
                ? 'Mode clair'
                : 'Mode sombre',
            onPressed: () {
              final current = ref.read(themeProvider);
              final next = current == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
              ref.read(themeProvider.notifier).setTheme(next);
            },
            icon: Icon(
              ref.watch(themeProvider) == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: _l10n.notifications,
            onPressed: () {
              Navigator.of(context).pushNamed(Routes.notifications);
            },
            icon: Builder(
              builder: (context) {
                final unreadCount =
                    ref.watch(unreadNotificationsCountProvider);
                if (unreadCount == 0) {
                  return const Icon(Icons.notifications_outlined);
                }
                return Badge(
                  label: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                  ),
                  child: const Icon(Icons.notifications_outlined),
                );
              },
            ),
          ),
          PopupMenuButton<String>(
            tooltip: _l10n.account,
            onSelected: (value) {
              if (value == 'logout') {
                _signOut();
              } else if (value.startsWith('lang_')) {
                _changeLanguage(value.substring(5));
              }
            },
            itemBuilder: (context) {
              final currentLanguage = Localizations.localeOf(context)
                  .languageCode;

              return [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Row(
                    children: [
                      const Icon(Icons.language),
                      const SizedBox(width: 12),
                      Text(_l10n.chooseLanguage),
                    ],
                  ),
                ),
                _languageItem('en', _l10n.english, currentLanguage),
                _languageItem('fr', _l10n.french, currentLanguage),
                _languageItem('ar', _l10n.arabic, currentLanguage),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout),
                      const SizedBox(width: 12),
                      Text(_isSigningOut ? _l10n.signingOut : _l10n.logout),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboard(greetingName),
          const SchedulesScreen(),
          const FavoritesScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: _l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.schedule_outlined),
            selectedIcon: const Icon(Icons.schedule),
            label: _l10n.schedules,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            selectedIcon: const Icon(Icons.favorite),
            label: _l10n.favorites,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: _l10n.profile,
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _languageItem(
    String code,
    String label,
    String currentLanguage,
  ) {
    return PopupMenuItem<String>(
      value: 'lang_$code',
      child: Row(
        children: [
          const SizedBox(width: 36),
          Text(label),
          const Spacer(),
          if (currentLanguage == code) const Icon(Icons.check, size: 18),
        ],
      ),
    );
  }

  Widget _buildDashboard(String name) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          _l10n.welcome(name),
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(_l10n.journeyStarts, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _l10n.travelSmarter,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_l10n.travelDescription),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.directions_transit_rounded,
                size: 56,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          _l10n.transport,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _TransportCard(
              title: _l10n.bus,
              icon: Icons.directions_bus_rounded,
              onTap: () => _openTransportLines(TransportType.bus),
            ),
            _TransportCard(
              title: _l10n.metro,
              icon: Icons.tram_rounded,
              onTap: () => _openTransportLines(TransportType.metro),
            ),
            _TransportCard(
              title: _l10n.train,
              icon: Icons.train_rounded,
              onTap: () => _openTransportLines(TransportType.train),
            ),
            _TransportCard(
              title: _l10n.tgm,
              icon: Icons.directions_railway_rounded,
              onTap: () => _openTransportLines(TransportType.tgm),
            ),
          ],
        ),
        if (_isBannerVisible) ...[
          const SizedBox(height: 14),
          BannerAdWidget(
            onDismiss: () {
              setState(() {
                _isBannerVisible = false;
              });
            },
          ),
          const SizedBox(height: 14),
        ] else
          const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _TransportCard(
              title: _l10n.transportStations,
              icon: Icons.location_on_outlined,
              onTap: _openTransportStations,
            ),
            _TransportCard(
              title: _l10n.tripPlanner,
              icon: Icons.alt_route_rounded,
              onTap: () {
                InterstitialAdService.instance.showAdIfReady(
                  onComplete: () {
                    if (mounted) {
                      Navigator.of(context).pushNamed(Routes.tripPlanner);
                    }
                  },
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _l10n.communityReports,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: Text(_l10n.reportProblem),
              onPressed: () {
                Navigator.of(context).pushNamed(Routes.createReport);
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildRecentReports(),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.notifications_active_outlined),
            ),
            title: Text(_l10n.transportUpdates),
            subtitle: Text(_l10n.updatesDescription),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).pushNamed(Routes.notifications);
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildRecentReports() {
    final reportsAsync = ref.watch(recentReportsProvider);

    return reportsAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Erreur : $error'),
        ),
      ),
      data: (reports) {
        if (reports.isEmpty) {
          return Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.5),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Aucun signalement récent. Tout semble calme sur le réseau !',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: reports.take(5).map((report) {
            return ReportCard(report: report);
          }).toList(),
        );
      },
    );
  }
}

class _TransportCard extends StatelessWidget {
  const _TransportCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: colors.primary),
              const SizedBox(height: 10),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
