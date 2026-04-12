import 'package:shelf/shelf.dart';

import '../response/response.dart';

/// Requires `Authorization: Bearer <token>` for authuser routes.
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
