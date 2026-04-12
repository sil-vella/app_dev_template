import 'package:shelf/shelf.dart';

/// Interfaces for route registration. Feature modules depend on this contract
/// (and may use [core/http/response/response.dart] for consistent response bodies).
abstract interface class ApplicationRouteSink {
  void publicGet(String path, Handler handler);
  void publicPost(String path, Handler handler);
  void publicPut(String path, Handler handler);
  void publicDelete(String path, Handler handler);

  void authuserGet(String path, Handler handler);
  void authuserPost(String path, Handler handler);
  void authuserPut(String path, Handler handler);
  void authuserDelete(String path, Handler handler);

  void serviceGet(String path, Handler handler);
  void servicePost(String path, Handler handler);
  void servicePut(String path, Handler handler);
  void serviceDelete(String path, Handler handler);
}
