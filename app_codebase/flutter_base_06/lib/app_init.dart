import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/navigation/app_drawer_registry.dart';
import 'core/navigation/app_route_registry.dart';
import 'modules/module_registry.dart';

/// Builds the router, theme, and starts the Flutter app (mirrors `startApp` in dart_bkend).
void startApp() {
  WidgetsFlutterBinding.ensureInitialized();
  resetAppRouteRegistry();
  resetAppDrawerRegistry();
  registerApplicationModules(appRouteSink, appDrawerSink);
  final router = buildAppGoRouter();
  runApp(_WfRootApp(router: router));
}

/// Same root widget tree as production; useful in widget tests.
Widget wfRootAppForTesting(GoRouter router) => _WfRootApp(router: router);

class _WfRootApp extends StatelessWidget {
  const _WfRootApp({required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'WF Template',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routerConfig: router,
    );
  }
}
