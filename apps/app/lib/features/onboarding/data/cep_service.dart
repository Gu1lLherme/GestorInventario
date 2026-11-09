import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class CepAddress {
  const CepAddress({
    required this.cep,
    required this.street,
    required this.complement,
    required this.neighborhood,
    required this.city,
    required this.state,
  });

  final String cep;
  final String street;
  final String complement;
  final String neighborhood;
  final String city;
  final String state;
}

class CepLookupException implements Exception {
  const CepLookupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class CepService {
  CepService({http.Client? client, this.timeout = const Duration(seconds: 8)})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;

  Future<CepAddress> lookup(String digits) async {
    if (!RegExp(r'^\d{8}$').hasMatch(digits)) {
      throw const CepLookupException('Informe um CEP com 8 dígitos.');
    }

    try {
      final response = await _client
          .get(Uri.https('viacep.com.br', '/ws/$digits/json/'))
          .timeout(timeout);
      if (response.statusCode != 200) {
        throw const CepLookupException(
          'Não foi possível consultar o CEP agora. Preencha manualmente.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const CepLookupException('Resposta de CEP inválida.');
      }
      final values = Map<String, dynamic>.from(decoded);
      if (values['erro'] == true || values['erro'] == 'true') {
        throw const CepLookupException(
          'CEP não encontrado. Confira ou preencha o endereço manualmente.',
        );
      }
      String field(String name) => values[name]?.toString().trim() ?? '';
      return CepAddress(
        cep: field('cep'),
        street: field('logradouro'),
        complement: field('complemento'),
        neighborhood: field('bairro'),
        city: field('localidade'),
        state: field('uf'),
      );
    } on CepLookupException {
      rethrow;
    } on TimeoutException {
      throw const CepLookupException(
        'A consulta demorou demais. Preencha o endereço manualmente.',
      );
    } on FormatException {
      throw const CepLookupException('Resposta de CEP inválida.');
    } catch (_) {
      throw const CepLookupException(
        'Falha ao consultar o CEP. Preencha o endereço manualmente.',
      );
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
