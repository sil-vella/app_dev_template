import 'http_request.dart';
import 'http_response.dart';

typedef HttpAction = Future<void> Function(
  HttpRequest request,
  HttpResponse response,
);
