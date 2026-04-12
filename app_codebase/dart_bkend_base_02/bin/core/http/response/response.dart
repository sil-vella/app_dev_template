import 'dart:convert';

import 'package:shelf/shelf.dart';

/// Shared JSON envelope for all HTTP responses.
Map<String, Object?> jsonSuccessBody(Object? data) => {
      'ok': true,
      'data': data,
    };

Map<String, Object?> jsonErrorBody({
  required String code,
  required String message,
}) =>
    {
      'ok': false,
      'error': {
        'code': code,
        'message': message,
      },
    };

Response jsonOk(Object? data, {int status = 200}) => Response(
      status,
      body: jsonEncode(jsonSuccessBody(data)),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Maps logical errors to HTTP status codes and the same JSON shape as success.
Response jsonError({
  required String code,
  required String message,
  int status = 400,
}) =>
    Response(
      status,
      body: jsonEncode(jsonErrorBody(code: code, message: message)),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
