import 'package:shelf/shelf.dart';

import 'http_response_contract.dart';

/// Interfaces for route registration. Feature modules depend on this contract
/// and [HttpResponseContract] for JSON bodies (not on response implementation).
///
/// For [authuserGet] / [authuserPost] / … and [serviceGet] / …, [path] is
/// **tier-relative**: the HTTP core prepends `/authuser` or `/service`. Do not
/// embed those segments in [path] (e.g. use `/user/profile`, not
/// `/authuser/user/profile`). [publicGet] / … use [path] as the full URL path.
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
