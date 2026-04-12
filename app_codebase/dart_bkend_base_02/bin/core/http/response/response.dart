import 'dart:convert';

import 'package:shelf/shelf.dart';

import '../contracts/http_response_contract.dart';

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

Response _shelfJsonOk(Object? data, {int status = 200}) => Response(
      status,
      body: jsonEncode(jsonSuccessBody(data)),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

Response _shelfJsonError({
  required String code,
  required String message,
  int status = 400,
}) =>
    Response(
      status,
      body: jsonEncode(jsonErrorBody(code: code, message: message)),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Used by HTTP core (e.g. middleware); modules should use [HttpResponseContract] only.
Response jsonOk(Object? data, {int status = 200}) =>
    _shelfJsonOk(data, status: status);

/// Maps logical errors to HTTP status codes and the same JSON shape as success.
Response jsonError({
  required String code,
  required String message,
  int status = 400,
}) =>
    _shelfJsonError(code: code, message: message, status: status);

final class ShelfJsonHttpResponses implements HttpResponseContract {
  const ShelfJsonHttpResponses();

  @override
  Response jsonOk(Object? data, {int status = 200}) =>
      _shelfJsonOk(data, status: status);

  @override
  Response jsonError({
    required String code,
    required String message,
    int status = 400,
  }) =>
      _shelfJsonError(code: code, message: message, status: status);
}

/// Default [HttpResponseContract] for composition root wiring.
const HttpResponseContract httpResponses = ShelfJsonHttpResponses();
