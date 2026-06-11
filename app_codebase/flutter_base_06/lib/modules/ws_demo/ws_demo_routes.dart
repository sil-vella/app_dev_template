import 'package:go_router/go_router.dart';

import '../../core/navigation/contracts/register_route_contract.dart';
import 'ws_demo_screen.dart';

void registerWsDemoRoutes(AppRouteSink routes) {
  routes.addRoutes([
    GoRoute(
      path: '/ws-demo',
      name: 'ws-demo',
      builder: (context, state) => const WsDemoScreen(),
    ),
  ]);
}
