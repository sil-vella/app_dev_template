import 'dart:io';

import 'package:shelf/shelf.dart';

import '../responses.dart';

/// Require `X-Service-Token` matching [Platform.environment] `SERVICE_TOKEN`.
Middleware serviceTokenGuard() {
  return (Handler inner) {
    return (Request request) async {
      final expected = Platform.environment['SERVICE_TOKEN']?.trim() ?? '';
      if (expected.isEmpty) {
        return shelfApiError(
          'service_token_not_configured',
          'Set SERVICE_TOKEN in the environment.',
          503,
        );
      }
      final got = _header(request, 'X-Service-Token')?.trim() ?? '';
      if (got != expected) {
        return shelfApiError(
          'unauthorized',
          'Invalid or missing service token.',
          401,
        );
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
