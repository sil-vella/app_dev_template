/// Wrap handlers registered through the service methods on [ApplicationRouteSink].
///
/// Before the inner handler runs, we require `X-Service-Key` to match `SERVICE_KEY` from the
/// environment. On failure we return JSON 403.
library;

import 'package:shelf/shelf.dart';

import '../../auth/auth_config.dart';
import '../../auth/secret_compare.dart';
import '../response/response.dart';

Middleware serviceGuard() {
  return (Handler inner) {
    return (Request request) async {
      final provided = request.headers['X-Service-Key'] ?? '';
      final expected = serviceKey();
      if (isProduction() && expected.isEmpty) {
        return jsonError(
          code: 'forbidden',
          message: 'Service authentication unavailable',
          status: 403,
        );
      }
      if (provided.isEmpty ||
          expected.isEmpty ||
          !secretsEqual(provided, expected)) {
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
