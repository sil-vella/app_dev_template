import 'http_module.dart';
import 'responses.dart';
import 'router_type.dart';

/// Core HTTP routes (owned by `core/http`, not feature modules).
///
/// Path prefix: blueprint roots only. Matches Python `core_routes`:
/// `GET /public/`, `GET /public/health`, `GET /authuser/health`, `GET /service/health`.
void registerCoreRoutes(HttpModule http) {
  http.addGet(RouterType.public, '/', (req, res) async {
    writeApiSuccess(res, {'message': 'Hello, World!'});
  });
  http.addGet(RouterType.public, '/health', (req, res) async {
    writeApiSuccess(res, {'status': 'ok'});
  });
  http.addGet(RouterType.authUser, '/health', (req, res) async {
    writeApiSuccess(res, {'status': 'ok'});
  });
  http.addGet(RouterType.service, '/health', (req, res) async {
    writeApiSuccess(res, {'status': 'ok'});
  });
}
