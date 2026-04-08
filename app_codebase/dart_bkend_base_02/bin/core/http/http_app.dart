import 'package:shelf/shelf.dart';

import '../../modules/module_registry.dart';
import 'http_module.dart';

/// Root HTTP [Handler] aggregating all routers.
///
/// Mounts:
/// - `/public/...`
/// - `/authuser/...`
/// - `/service/...`
Handler createHttpHandler() {
  final http = HttpModule();
  registerApplicationRoutes(http);
  return http.buildRootHandler();
}
