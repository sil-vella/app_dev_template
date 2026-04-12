import 'package:shelf/shelf.dart';

import '../../modules/module_registry.dart';

/// Root HTTP [Handler]. Wire routing and middleware here when you extend the stack.
Handler createHttpHandler() {
  registerApplicationRoutes();
  return (Request request) => Response.ok(
        'HTTP placeholder — implement routing in core/http/http_app.dart',
        headers: {'content-type': 'text/plain; charset=utf-8'},
      );
}
