import 'package:shelf/shelf.dart';

import '../../modules/module_registry.dart';
import 'service/routes.dart';

/// Root HTTP handler: registers module routes, then serves the composed router.
Handler createHttpHandler() {
  resetRouteRegistry();
  registerApplicationRoutes();
  return buildApplicationHandler();
}
