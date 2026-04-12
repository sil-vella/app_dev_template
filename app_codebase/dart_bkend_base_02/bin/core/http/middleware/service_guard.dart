import 'package:shelf/shelf.dart';

import '../response/response.dart';

/// Requires `X-Service-Key` for service-to-service routes.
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
