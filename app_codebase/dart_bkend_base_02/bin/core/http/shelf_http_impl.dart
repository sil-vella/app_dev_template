import 'dart:convert';

import 'package:shelf/shelf.dart';

import 'contracts/http_request.dart';
import 'contracts/http_response.dart';

/// [HttpRequest] backed by Shelf [Request].
class ShelfHttpRequest implements HttpRequest {
  ShelfHttpRequest(this._request);

  final Request _request;

  @override
  String get method => _request.method;

  @override
  String get path => _request.url.path;

  @override
  Map<String, String> get headers => _request.headers;
}

/// [HttpResponse] that builds a Shelf [Response].
class ShelfHttpResponse implements HttpResponse {
  Response? _response;

  @override
  void text(String body, {int status = 200}) {
    _response = Response(status, body: body);
  }

  @override
  void json(Map<String, dynamic> data, {int status = 200}) {
    _response = Response(
      status,
      body: jsonEncode(data),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  Response toShelfResponse() {
    return _response ?? Response(500, body: 'No response written');
  }
}
