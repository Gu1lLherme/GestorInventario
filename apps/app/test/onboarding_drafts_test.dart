import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/features/onboarding/domain/onboarding_drafts.dart';

void main() {
  test('familiar usa os campos existentes do Supabase', () {
    const draft = OnboardingFamilyDraft(
      name: 'Ana Silva',
      cpf: '52998224725',
      kinship: 'filha',
      phone: '11999999999',
    );

    expect(draft.toValues('inv-1'), {
      'inventario_id': 'inv-1',
      'nome': 'Ana Silva',
      'cpf': '52998224725',
      'parentesco': 'filha',
      'papel_espolio': 'herdeiro',
      'percentual_partilha': 0,
      'telefone': '11999999999',
    });
  });

  test('bem persiste endereço em colunas estruturadas', () {
    const draft = OnboardingAssetDraft(
      type: 'imovel',
      description: 'Casa da família',
      value: 450000,
      address: OnboardingAddressDraft(
        cep: '01001-000',
        street: 'Praça da Sé',
        number: '10',
        neighborhood: 'Sé',
        city: 'São Paulo',
        state: 'SP',
      ),
    );

    final values = draft.toValues('inv-1');
    expect(values['natureza'], 'ativo');
    expect(values['cep'], '01001000');
    expect(values['logradouro'], 'Praça da Sé');
    expect(values['numero'], '10');
    expect(values['cidade'], 'São Paulo');
    expect(values['uf'], 'SP');
    expect(values.containsKey('observacoes'), isFalse);
  });
}
