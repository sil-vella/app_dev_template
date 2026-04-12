import '../core/http/response/response.dart';
import '../core/http/service/routes.dart';
import 'service/service_app.dart';
import 'user/user_app.dart';

/// Wire feature modules into the HTTP layer from [createHttpHandler] when you add routes.
void registerApplicationRoutes() {
  registerUserRoutes(applicationRoutes, httpResponses);
  registerServiceRoutes(applicationRoutes, httpResponses);
}
