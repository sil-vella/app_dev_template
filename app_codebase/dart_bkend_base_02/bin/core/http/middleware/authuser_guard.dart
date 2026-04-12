/// Wrap handlers registered through the authuser methods on [ApplicationRouteSink].
///
/// Before the inner handler runs, we require an `Authorization` header that starts with
/// `Bearer ` (case-insensitive). If it is missing or wrong, we return JSON with HTTP 401 and skip
/// the route. If it passes, the request continues to the inner handler.
library;

import 'package:shelf/shelf.dart';

import '../response/response.dart';

Middleware authuserGuard() {
  return (Handler inner) {
    return (Request request) async {
      final auth = request.headers['Authorization'];
      if (auth == null || !auth.toLowerCase().startsWith('bearer ')) {
        return jsonError(
          code: 'unauthorized',
          message: 'Bearer token required',
          status: 401,
        );
      }
      return inner(request);
    };
  };
}
