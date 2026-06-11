/// Wrap handlers registered through the authuser methods on [ApplicationRouteSink].
///
/// Before the inner handler runs, we require a valid Bearer access JWT. On success we attach
/// user context to [Request.context]. On failure we return JSON 401.
library;

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:shelf/shelf.dart';

import '../../auth/auth_context.dart';
import '../../auth/jwt_token_service.dart';
import '../response/response.dart';

String? _extractBearerToken(Request request) {
  final auth = request.headers['Authorization'];
  if (auth == null || !auth.toLowerCase().startsWith('bearer ')) {
    return null;
  }
  final token = auth.substring(7).trim();
  return token.isEmpty ? null : token;
}

Middleware authuserGuard() {
  return (Handler inner) {
    return (Request request) async {
      final token = _extractBearerToken(request);
      if (token == null) {
        return jsonError(
          code: 'unauthorized',
          message: 'Bearer token required',
          status: 401,
        );
      }
      try {
        final ctx = tokenService.verifyAccess(token);
        final updated = request.change(
          context: {
            ...request.context,
            authUserIdContextKey: ctx.userId,
            authClaimsContextKey: ctx.claims,
          },
        );
        return inner(updated);
      } on JWTExpiredException {
        return jsonError(
          code: 'token_expired',
          message: 'Access token expired',
          status: 401,
        );
      } on JWTException {
        return jsonError(
          code: 'invalid_token',
          message: 'Invalid access token',
          status: 401,
        );
      }
    };
  };
}
