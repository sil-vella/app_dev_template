import 'package:shelf/shelf.dart';

import '../contracts/register_route_contract.dart';
import '../middleware/authuser_guard.dart';
import '../middleware/service_guard.dart';
import '../response/response.dart';

/// Maps three route classes: [public] (no middleware), [authuser], [service] (each with middleware).
/// Authuser/service paths are built as `/<tier prefix><tier-relative path>`; see [ApplicationRouteSink].
const String _prefixAuthuser = '/authuser';
const String _prefixService = '/service';

final ApplicationRouteSink applicationRoutes = _RouteRegistry._instance;

void resetRouteRegistry() => _RouteRegistry._instance.clear();

Handler buildApplicationHandler() {
  return _RouteRegistry._instance._dispatch;
}

String _normalizePath(String path) {
  if (path.isEmpty) return '/';
  if (path != '/' && path.endsWith('/')) {
    return path.substring(0, path.length - 1);
  }
  return path;
}

/// Joins a tier prefix with a tier-relative path from module registration.
String _joinTierPath(String tierPrefix, String path) {
  final p = _normalizePath(path);
  if (tierPrefix.isEmpty) return p;
  if (p == '/') return tierPrefix;
  return '$tierPrefix$p';
}

class _RouteRegistry implements ApplicationRouteSink {
  _RouteRegistry._();

  static final _RouteRegistry _instance = _RouteRegistry._();

  final Map<String, Handler> _routes = {};

  void clear() => _routes.clear();

  void _add(String method, String path, Handler handler) {
    final key = '${method.toUpperCase()} ${_normalizePath(path)}';
    _routes[key] = handler;
  }

  Handler _wrapAuthuser(Handler inner) =>
      Pipeline().addMiddleware(authuserGuard()).addHandler(inner);

  Handler _wrapService(Handler inner) =>
      Pipeline().addMiddleware(serviceGuard()).addHandler(inner);

  @override
  void publicGet(String path, Handler handler) => _add('GET', path, handler);

  @override
  void publicPost(String path, Handler handler) => _add('POST', path, handler);

  @override
  void publicPut(String path, Handler handler) => _add('PUT', path, handler);

  @override
  void publicDelete(String path, Handler handler) =>
      _add('DELETE', path, handler);

  @override
  void authuserGet(String path, Handler handler) => _add(
        'GET',
        _joinTierPath(_prefixAuthuser, path),
        _wrapAuthuser(handler),
      );

  @override
  void authuserPost(String path, Handler handler) => _add(
        'POST',
        _joinTierPath(_prefixAuthuser, path),
        _wrapAuthuser(handler),
      );

  @override
  void authuserPut(String path, Handler handler) => _add(
        'PUT',
        _joinTierPath(_prefixAuthuser, path),
        _wrapAuthuser(handler),
      );

  @override
  void authuserDelete(String path, Handler handler) => _add(
        'DELETE',
        _joinTierPath(_prefixAuthuser, path),
        _wrapAuthuser(handler),
      );

  @override
  void serviceGet(String path, Handler handler) => _add(
        'GET',
        _joinTierPath(_prefixService, path),
        _wrapService(handler),
      );

  @override
  void servicePost(String path, Handler handler) => _add(
        'POST',
        _joinTierPath(_prefixService, path),
        _wrapService(handler),
      );

  @override
  void servicePut(String path, Handler handler) => _add(
        'PUT',
        _joinTierPath(_prefixService, path),
        _wrapService(handler),
      );

  @override
  void serviceDelete(String path, Handler handler) => _add(
        'DELETE',
        _joinTierPath(_prefixService, path),
        _wrapService(handler),
      );

  Future<Response> _dispatch(Request request) async {
    final method = request.method.toUpperCase();
    final path = _normalizePath(request.url.path);
    final key = '$method $path';
    final handler = _routes[key];
    if (handler == null) {
      return jsonError(
        code: 'not_found',
        message: 'No route for $method $path',
        status: 404,
      );
    }
    return await handler(request);
  }
}
