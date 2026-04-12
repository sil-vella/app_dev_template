import '../../core/http/http_module.dart';
import '../../core/http/responses.dart';
import '../../core/http/router_type.dart';

void registerServiceRoutes(HttpModule http) {
  http.addGet(RouterType.service, '/internal/ping', (req, res) async {
    writeApiSuccess(res, {'pong': true});
  });
}
