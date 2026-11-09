import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

Handler createApiHandler() {
  final router = Router()
    ..get('/health', (Request request) {
      return Response.ok(
        jsonEncode({
          'service': 'gestor-inventario-api',
          'status': 'ok',
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        }),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

  return const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(_defaultHeaders())
      .addHandler(router.call);
}

Middleware _defaultHeaders() =>
    (innerHandler) => (request) async {
      final response = await innerHandler(request);
      return response.change(
        headers: {
          ...response.headers,
          'x-content-type-options': 'nosniff',
          'x-frame-options': 'DENY',
          'referrer-policy': 'no-referrer',
        },
      );
    };
