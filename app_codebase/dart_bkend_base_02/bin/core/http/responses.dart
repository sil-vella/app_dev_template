import 'dart:convert';

import 'package:shelf/shelf.dart';

import 'contracts/http_response.dart';

/// Shared JSON envelope (same shape as Python `core.http.responses`).
Map<String, dynamic> apiSuccessBody([Object? data]) => {
      'ok': true,
      'data': data,
      'error': null,
    };

Map<String, dynamic> apiErrorBody(String code, String message) => {
      'ok': false,
      'data': null,
      'error': {
        'code': code,
        'message': message,
      },
    };

/// Write success envelope via [HttpResponse.json].
void writeApiSuccess(HttpResponse res, [Object? data]) {
  res.json(apiSuccessBody(data));
}

/// Shelf [Response] for middleware / guards (no [HttpResponse]).
Response shelfApiError(String code, String message, int status) {
  return Response(
    status,
    body: jsonEncode(apiErrorBody(code, message)),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}
