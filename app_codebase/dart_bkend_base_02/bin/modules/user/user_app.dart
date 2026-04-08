import '../../core/http/http_module.dart';
import '../../core/http/router_type.dart';

void registerUserRoutes(HttpModule http) {
  http.addGet(RouterType.authUser, '/user/profile', (req, res) async {
    res.text('OK');
  });
}
