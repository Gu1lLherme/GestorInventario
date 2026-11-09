import 'dart:convert';

import 'package:gestor_inventario_api/src/app.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  test('GET /health informa que a API está disponível', () async {
    final response = await createApiHandler()(
      Request('GET', Uri.parse('http://localhost/health')),
    );
    final body =
        jsonDecode(await response.readAsString()) as Map<String, dynamic>;

    expect(response.statusCode, 200);
    expect(body['status'], 'ok');
    expect(body['service'], 'gestor-inventario-api');
  });
}
