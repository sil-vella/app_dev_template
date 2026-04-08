/// Basic HTTP request data for handlers (framework-agnostic).
abstract class HttpRequest {
  String get method;

  String get path;

  Map<String, String> get headers;
}
