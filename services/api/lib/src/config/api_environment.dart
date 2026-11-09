import 'dart:io';

final class ApiEnvironment {
  const ApiEnvironment({required this.address, required this.port});

  factory ApiEnvironment.fromPlatform() {
    final rawPort = Platform.environment['PORT'] ?? '8080';
    final port = int.tryParse(rawPort);
    if (port == null || port < 1 || port > 65535) {
      throw StateError('PORT deve ser um número entre 1 e 65535.');
    }

    return ApiEnvironment(
      address: Platform.environment['HOST'] ?? InternetAddress.anyIPv4.address,
      port: port,
    );
  }

  final String address;
  final int port;
}
