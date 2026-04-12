/// Wrap handlers registered through the service methods on [ApplicationRouteSink].
///
/// Before the inner handler runs, we require a non-empty `X-Service-Key` header. If it is missing,
/// we return JSON with HTTP 403 and skip the handler. Otherwise the inner handler runs as usual.
library;

import 'package:shelf/shelf.dart';

import '../response/response.dart';

Middleware serviceGuard() {
  return (Handler inner) {
    return (Request request) async {
      final key = request.headers['X-Service-Key'];
      if (key == null || key.isEmpty) {
        return jsonError(
          code: 'forbidden',
          message: 'Service key required',
          status: 403,
        );
      }
      return inner(request);
    };
  };
}
