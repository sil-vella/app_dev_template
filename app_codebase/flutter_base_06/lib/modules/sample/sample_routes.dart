import 'package:go_router/go_router.dart';

import '../../core/navigation/contracts/register_route_contract.dart';
import 'sample_screen.dart';

void registerSampleRoutes(AppRouteSink routes) {
  routes.addRoutes([
    GoRoute(
      path: '/sample',
      name: 'sample',
      builder: (context, state) => const SampleScreen(),
    ),
  ]);
}
