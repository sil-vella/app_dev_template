import 'package:go_router/go_router.dart';

import '../../core/navigation/contracts/register_route_contract.dart';
import 'home_screen.dart';

void registerHomeRoutes(AppRouteSink routes) {
  routes.addRoutes([
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
  ]);
}
