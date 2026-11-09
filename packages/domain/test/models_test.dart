import 'package:test/test.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';

void main() {
  test('Bem converte numeric textual e preserva payload de escrita', () {
    final bem = Bem.fromJson({
      'id': 'bem-1',
      'inventario_id': 'inv-1',
      'natureza': 'ativo',
      'tipo': 'imovel',
      'descricao': 'Casa',
      'valor': '450000.50',
      'cep': '01001000',
      'logradouro': 'Praça da Sé',
      'numero': '10',
      'cidade': 'São Paulo',
      'uf': 'SP',
    });
    expect(bem.valor, 450000.5);
    expect(bem.toJson()['inventario_id'], 'inv-1');
    expect(bem.cep, '01001000');
    expect(bem.toJson()['logradouro'], 'Praça da Sé');
  });

  test('Painel de auditoria desserializa as quatro seções', () {
    final painel = PainelAuditoria.fromJson({
      'resumo': {'inventario_id': 'inv-1', 'nome_falecido': 'Ana'},
      'herdeiros': <dynamic>[],
      'bens': <dynamic>[],
      'transacoes': <dynamic>[],
    });
    expect(painel.resumo.nomeFalecido, 'Ana');
    expect(painel.bens, isEmpty);
  });
}
