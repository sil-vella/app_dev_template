import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart' as shelf_router;

import 'contracts/http_action.dart';
import 'router_type.dart';
import 'shelf_http_impl.dart';

/// Holds three Shelf [shelf_router.Router]s and mounts them under fixed prefixes.
///
/// Use [addGet] / [addPost] for feature routes so handlers see [HttpRequest] / [HttpResponse]
/// instead of Shelf types. Core stubs use Shelf directly.
class HttpModule {
  HttpModule() {
    _registerCoreStubs();
  }

  final shelf_router.Router _public = shelf_router.Router();
  final shelf_router.Router _authUser = shelf_router.Router();
  final shelf_router.Router _service = shelf_router.Router();

  void _registerCoreStubs() {
    for (final r in [_public, _authUser, _service]) {
      r.get('/', (Request req) => Response.ok('OK'));
      r.get('/health', (Request req) => Response.ok('OK'));
    }
  }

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
  Handler buildRootHandler() {
    final root = shelf_router.Router()
      ..mount('/public/', _public.call)
      ..mount('/authuser/', _authUser.call)
      ..mount('/service/', _service.call);
    return root.call;
  }
}

extension HttpModuleRouters on HttpModule {
  shelf_router.Router get public => router(RouterType.public);
  shelf_router.Router get authUser => router(RouterType.authUser);
  shelf_router.Router get service => router(RouterType.service);
}
