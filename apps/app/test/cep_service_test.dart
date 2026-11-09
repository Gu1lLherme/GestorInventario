import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/features/onboarding/data/cep_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('consulta o ViaCEP e converte o endereço', () async {
    final service = CepService(
      client: MockClient((request) async {
        expect(
          request.url.toString(),
          'https://viacep.com.br/ws/01001000/json/',
        );
        return http.Response(
          '''{"cep":"01001-000","logradouro":"Praça da Sé","complemento":"lado ímpar","bairro":"Sé","localidade":"São Paulo","uf":"SP"}''',
          200,
        );
      }),
    );

    final address = await service.lookup('01001000');

    expect(address.street, 'Praça da Sé');
    expect(address.city, 'São Paulo');
    expect(address.state, 'SP');
  });

  test('traduz CEP inexistente em erro de domínio', () async {
    final service = CepService(
      client: MockClient((_) async => http.Response('{"erro":true}', 200)),
    );

    expect(
      () => service.lookup('99999999'),
      throwsA(
        isA<CepLookupException>().having(
          (error) => error.message,
          'mensagem',
          contains('não encontrado'),
        ),
      ),
    );
  });
}
