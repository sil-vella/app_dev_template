import 'package:shelf/shelf.dart';

import '../responses.dart';

/// Require `Authorization: Bearer <token>` for every `/authuser/*` request.
Middleware authUserBearerGuard() {
  return (Handler inner) {
    return (Request request) async {
      final auth = _header(request, 'Authorization');
      if (auth == null || !auth.startsWith('Bearer ')) {
        return shelfApiError(
          'unauthorized',
          'Expected "Authorization: Bearer <token>".',
          401,
        );
      }
      final token = auth.substring(7).trim();
      if (token.isEmpty) {
        return shelfApiError('unauthorized', 'Bearer token is empty.', 401);
      }
      return inner(request);
    };
  };
}

String? _header(Request request, String name) {
  final lower = name.toLowerCase();
  for (final e in request.headers.entries) {
    if (e.key.toLowerCase() == lower) return e.value;
  }
  return null;
}
