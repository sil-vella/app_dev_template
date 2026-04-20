/// Accumulates [RouteBase] trees from modules and builds a single [GoRouter].
///
/// Call [resetAppRouteRegistry] before [registerApplicationModules] so tests and hot restarts
/// do not accumulate duplicate routes.
library;

import 'package:go_router/go_router.dart';

import 'app_shell.dart';
import 'contracts/register_route_contract.dart';

final AppRouteSink appRouteSink = _AppRouteRegistry._instance;

void resetAppRouteRegistry() => _AppRouteRegistry._instance.clear();

/// Builds a router from the current sink contents. Call after registration.
///
/// Wraps module routes in a [ShellRoute] so [AppShell] can provide a Material 3
/// [NavigationDrawer] once for the whole app.
GoRouter buildAppGoRouter() {
  final routes = List<RouteBase>.of(_AppRouteRegistry._instance._routes);
  return GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: routes,
      ),
    ],
  );
}

class _AppRouteRegistry implements AppRouteSink {
  _AppRouteRegistry._();

  static final _AppRouteRegistry _instance = _AppRouteRegistry._();

  final List<RouteBase> _routes = [];

  void clear() => _routes.clear();

  @override
  void addRoutes(List<RouteBase> routes) => _routes.addAll(routes);
}
