import 'dart:io';

import 'package:gestor_inventario_api/src/app.dart';
import 'package:gestor_inventario_api/src/config/api_environment.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final environment = ApiEnvironment.fromPlatform();
  final server = await shelf_io.serve(
    createApiHandler(),
    environment.address,
    environment.port,
  );

  stdout.writeln(
    'Gestor Inventário API disponível em '
    'http://${server.address.host}:${server.port}',
  );
}
