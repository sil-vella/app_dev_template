import 'package:shelf/shelf.dart';

/// JSON envelope responses for feature modules (implementation under [core/http/response/]).
abstract interface class HttpResponseContract {
  Response jsonOk(Object? data, {int status});

  Response jsonError({
    required String code,
    required String message,
    int status,
  });
}
