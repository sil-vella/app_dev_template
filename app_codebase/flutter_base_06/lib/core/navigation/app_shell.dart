import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_drawer_registry.dart';
import 'contracts/register_drawer_contract.dart';

/// App chrome: one [Scaffold] owns the [NavigationDrawer] so [openDrawer] and M3
/// navigation patterns work (avoid a drawer on an outer shell and a second [Scaffold] per route).
///
/// Drawer rows come from [appDrawerDestinations] (populated via [AppDrawerSink] in each module).
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _indexForLocation(String location, List<AppDrawerDestination> destinations) {
    final normalized = location.isEmpty ? '/' : location;
    for (var i = 0; i < destinations.length; i++) {
      final p = destinations[i].path;
      if (normalized == p || normalized.startsWith('$p/')) {
        return i;
      }
    }
    return 0;
  }

  String _titleForLocation(String location, List<AppDrawerDestination> destinations) {
    final normalized = location.isEmpty ? '/' : location;
    for (final d in destinations) {
      final p = d.path;
      if (normalized == p || normalized.startsWith('$p/')) {
        return d.appBarTitle;
      }
    }
    return 'WF Template';
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final destinations = appDrawerDestinations;
    final selectedIndex = destinations.isEmpty
        ? null
        : _indexForLocation(location, destinations);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(_titleForLocation(location, destinations)),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
        ),
        actions: [
          if (location.startsWith('/sample'))
            IconButton(
              icon: const Icon(Icons.home_outlined),
              tooltip: 'Home',
              onPressed: () => context.go('/'),
            ),
        ],
      ),
      drawer: destinations.isEmpty
          ? null
          : NavigationDrawer(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                context.go(destinations[index].path);
                Navigator.of(context).pop();
              },
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 16, 10),
                  child: Text(
                    'WF Template',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const Divider(indent: 28, endIndent: 28),
                for (final d in destinations)
                  NavigationDrawerDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
      body: widget.child,
    );
  }
}
