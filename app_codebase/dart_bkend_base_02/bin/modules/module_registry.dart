import '../core/errors/module_error_registry.dart';
import '../core/http/response/response.dart';
import '../core/http/service/routes.dart';
import '../core/ws/service/channel_registry.dart';
import 'auth/auth_app.dart';
import 'service/service_app.dart';
import 'user/user_app.dart';
import 'ws/demo_errors.dart';
import 'ws/demo_ws_app.dart';

/// Wire feature modules into the HTTP layer from [createHttpHandler] when you add routes.
void registerApplicationRoutes() {
  registerUserRoutes(applicationRoutes, httpResponses);
  registerServiceRoutes(applicationRoutes, httpResponses);
  registerAuthRoutes(applicationRoutes, httpResponses);
}

/// Register module-owned error codes at startup.
void registerApplicationErrors() {
  registerDemoErrors(moduleErrorRegistrar);
}

/// Wire WebSocket channel modules.
void registerApplicationWsChannels() {
  registerDemoWsChannels(applicationWsSink);
}
