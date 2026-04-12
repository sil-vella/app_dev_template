import 'package:shelf/shelf.dart';

import '../../core/http/contracts/register_route_contract.dart';
import '../../core/http/response/response.dart';

void registerUserRoutes(ApplicationRouteSink routes) {
  routes.publicGet(
    '/',
    (Request request) async => jsonOk({'message': 'dart_bkend_base_02'}),
  );
  routes.authuserGet(
    '/authuser/user/profile',
    (Request request) async => jsonOk({'module': 'user', 'profile': 'example'}),
  );
}
