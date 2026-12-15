import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../core/session_controller.dart';
import '../bookings/bookings_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../explore/explore_screen.dart';
import '../profile/profile_screen.dart';
import '../provider_tools/provider_tools_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.session,
    required this.guest,
    required this.onSignIn,
    required this.onRegister,
    required this.onSignedOut,
  });

  final SessionController session;
  final bool guest;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  final VoidCallback onSignedOut;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  int _refreshVersion = 0;

  void _changed() => setState(() => _refreshVersion++);

  @override
  Widget build(BuildContext context) {
    final user = widget.session.user;
    final provider = user?['role'] == 'provider';
    final destinations = widget.guest
        ? const [
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              label: 'Explore',
            ),
          ]
        : provider
        ? const [
            NavigationDestination(
              icon: Icon(Icons.home_repair_service_outlined),
              selectedIcon: Icon(Icons.home_repair_service_rounded),
              label: 'Services',
            ),
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Requests',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'Manage',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Bookings',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ];

    final pages = widget.guest
        ? [
            ExploreScreen(
              key: ValueKey('explore-$_refreshVersion'),
              session: widget.session,
              onDataChanged: _changed,
              onSignIn: widget.onSignIn,
              onRegister: widget.onRegister,
              onSignedOut: widget.onSignedOut,
            ),
          ]
        : provider
        ? [
            ExploreScreen(
              key: ValueKey('provider-explore-$_refreshVersion'),
              session: widget.session,
              onDataChanged: _changed,
              onSignIn: widget.onSignIn,
              onRegister: widget.onRegister,
              onSignedOut: widget.onSignedOut,
            ),
            DashboardScreen(
              key: ValueKey('dashboard-$_refreshVersion'),
              session: widget.session,
            ),
            BookingsScreen(
              key: ValueKey('provider-bookings-$_refreshVersion'),
              session: widget.session,
              onChanged: _changed,
            ),
            ProviderToolsScreen(
              key: ValueKey('provider-tools-$_refreshVersion'),
              session: widget.session,
            ),
            ProfileScreen(
              key: ValueKey('provider-profile-$_refreshVersion'),
              session: widget.session,
              onSignedOut: widget.onSignedOut,
            ),
          ]
        : [
            ExploreScreen(
              key: ValueKey('customer-explore-$_refreshVersion'),
              session: widget.session,
              onDataChanged: _changed,
              onSignIn: widget.onSignIn,
              onRegister: widget.onRegister,
              onSignedOut: widget.onSignedOut,
            ),
            BookingsScreen(
              key: ValueKey('customer-bookings-$_refreshVersion'),
              session: widget.session,
              onChanged: _changed,
            ),
            ProfileScreen(
              key: ValueKey('customer-profile-$_refreshVersion'),
              session: widget.session,
              onSignedOut: widget.onSignedOut,
            ),
          ];

    if (_index >= pages.length) _index = 0;
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: widget.guest
          ? null
          : NavigationBar(
              height: 66,
              selectedIndex: _index,
              destinations: destinations,
              surfaceTintColor: Colors.transparent,
              indicatorShape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              animationDuration: const Duration(milliseconds: 180),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              elevation: 0,
              backgroundColor: AppTheme.background.withValues(alpha: .96),
              shadowColor: Colors.transparent,
              onDestinationSelected: (index) {
                setState(() {
                  if (_index == index) _refreshVersion++;
                  _index = index;
                });
              },
            ),
    );
  }
}
