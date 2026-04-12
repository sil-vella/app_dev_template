import '../core/http/http_module.dart';
import 'service/service_app.dart';
import 'user/user_app.dart';

/// Wires **feature** modules into [HttpModule] (under `modules/`).
///
/// Core routes are registered in [registerCoreRoutes] (`core/http/core_routes.dart`)
/// — not here.
///
/// **Path ownership:** each feature should namespace paths (e.g. `/user/...`,
/// `/internal/...`) so routes do not collide across teams.
void registerFeatureRoutes(HttpModule http) {
  registerUserRoutes(http);
  registerServiceRoutes(http);
}
