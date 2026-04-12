import 'package:shelf/shelf.dart';

import '../../modules/module_registry.dart';
import 'core_routes.dart';
import 'http_module.dart';

/// Root HTTP [Handler] aggregating all routers.
///
/// Startup order (aligned with Python `create_app`):
/// 1. Build [HttpModule] (three routers; tier middleware is applied in [HttpModule.buildRootHandler]).
/// 2. [registerCoreRoutes] — core-owned routes.
/// 3. [registerFeatureRoutes] — feature modules under `modules/` only.
/// 4. [HttpModule.buildRootHandler] — mount `/public/`, `/authuser/`, `/service/`.
///
/// Mounts:
/// - `/public/...`
/// - `/authuser/...` (requires `Authorization: Bearer`)
/// - `/service/...` (requires `X-Service-Token` + `SERVICE_TOKEN` env)
Handler createHttpHandler() {
  final http = HttpModule();
  registerCoreRoutes(http);
  registerFeatureRoutes(http);
  return http.buildRootHandler();
}
