import '../core/navigation/contracts/register_drawer_contract.dart';
import '../core/navigation/contracts/register_route_contract.dart';
import 'home/home_drawer.dart';
import 'home/home_routes.dart';
import 'sample/sample_drawer.dart';
import 'sample/sample_routes.dart';
import 'ws_demo/ws_demo_drawer.dart';
import 'ws_demo/ws_demo_routes.dart';

/// Wire feature modules: for each module, routes then drawer (same order as [startApp] expects).
void registerApplicationModules(AppRouteSink routes, AppDrawerSink drawer) {
  registerHomeRoutes(routes);
  registerHomeDrawer(drawer);
  registerSampleRoutes(routes);
  registerSampleDrawer(drawer);
  registerWsDemoRoutes(routes);
  registerWsDemoDrawer(drawer);
}
