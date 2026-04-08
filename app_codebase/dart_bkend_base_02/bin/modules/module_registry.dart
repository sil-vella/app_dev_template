import '../core/http/http_module.dart';
import 'service/service_app.dart';
import 'user/user_app.dart';

/// One place to wire feature modules into [HttpModule].
void registerApplicationRoutes(HttpModule http) {
  registerUserRoutes(http);
  registerServiceRoutes(http);
}
