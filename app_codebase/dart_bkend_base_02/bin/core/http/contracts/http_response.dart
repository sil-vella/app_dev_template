/// Basic HTTP response helpers for handlers (framework-agnostic).
abstract class HttpResponse {
  void text(String body, {int status = 200});

  void json(Map<String, dynamic> data, {int status = 200});
}
