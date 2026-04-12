import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart' as shelf_router;

import 'contracts/http_action.dart';
import 'middleware/authuser_middleware.dart';
import 'middleware/service_middleware.dart';
import 'router_type.dart';
import 'shelf_http_impl.dart';

/// Holds three Shelf [shelf_router.Router]s and mounts them under fixed prefixes.
///
/// Use [addGet] / [addPost] for routes so handlers see [HttpRequest] / [HttpResponse]
/// instead of Shelf types.
///
/// Tier guards ([authUserBearerGuard], [serviceTokenGuard]) wrap the authuser and
/// service routers when building the root handler — register them before routes
/// (middleware applies to all routes on that mount).
class HttpModule {
  HttpModule();

  final shelf_router.Router _public = shelf_router.Router();
  final shelf_router.Router _authUser = shelf_router.Router();
  final shelf_router.Router _service = shelf_router.Router();

  /// Register a GET handler using the basic HTTP contracts.
  void addGet(RouterType type, String path, HttpAction action) {
    router(type).get(path, _wrapAction(action));
  }

  /// Register a POST handler using the basic HTTP contracts.
  void addPost(RouterType type, String path, HttpAction action) {
    router(type).post(path, _wrapAction(action));
  }

  Handler _wrapAction(HttpAction action) {
    return (Request shelfRequest) async {
      final req = ShelfHttpRequest(shelfRequest);
      final res = ShelfHttpResponse();
      await action(req, res);
      return res.toShelfResponse();
    };
  }

  /// The Shelf router for this logical surface (paths are relative to the mount).
  shelf_router.Router router(RouterType type) {
    switch (type) {
      case RouterType.public:
        return _public;
      case RouterType.authUser:
        return _authUser;
      case RouterType.service:
        return _service;
    }
  }

  /// Root [Handler]: `/public/`, `/authuser/`, `/service/`.
  ///
  /// Authuser and service mounts are wrapped with tier middleware (Bearer /
  /// service token) before dispatch to the inner router.
  Handler buildRootHandler() {
    final authUserPipeline = Pipeline()
        .addMiddleware(authUserBearerGuard())
        .addHandler(_authUser.call);
    final servicePipeline = Pipeline()
        .addMiddleware(serviceTokenGuard())
        .addHandler(_service.call);

    final root = shelf_router.Router()
      ..mount('/public/', _public.call)
      ..mount('/authuser/', authUserPipeline)
      ..mount('/service/', servicePipeline);
    return root.call;
  }
}

extension HttpModuleRouters on HttpModule {
  shelf_router.Router get public => router(RouterType.public);
  shelf_router.Router get authUser => router(RouterType.authUser);
  shelf_router.Router get service => router(RouterType.service);
}
