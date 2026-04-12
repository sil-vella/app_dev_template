import 'package:shelf/shelf.dart';

import '../../core/http/contracts/register_route_contract.dart';
import '../../core/http/response/response.dart';

void registerServiceRoutes(ApplicationRouteSink routes) {
  routes.serviceGet(
    '/service/service/health',
    (Request request) async => jsonOk({'module': 'service', 'status': 'up'}),
  );
}
