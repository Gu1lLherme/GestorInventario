import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';

void main() {
  group('CPF', () {
    test('formata, normaliza e valida os dígitos verificadores', () {
      expect(formatCpfInput('52998224725'), '529.982.247-25');
      expect(InputSanitizers.digits('529.982.247-25'), '52998224725');
      expect(isValidCpf('529.982.247-25'), isTrue);
      expect(isValidCpf('529.982.247-24'), isFalse);
      expect(isValidCpf('111.111.111-11'), isFalse);
    });

    test('máscara rejeita letras e limita a onze dígitos', () {
      final result = AppInputFormatters.cpf.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '529a9822472599'),
      );
      expect(result.text, '529.982.247-25');
    });
  });

  test('telefone aceita formatos brasileiro fixo e celular', () {
    expect(formatPhoneInput('1133334444'), '(11) 3333-4444');
    expect(formatPhoneInput('11987654321'), '(11) 98765-4321');
    expect(AppValidators.optionalPhone('(11) 98765-4321'), isNull);
    expect(AppValidators.optionalPhone('(11) 1234'), isNotNull);

    final deletion = AppInputFormatters.phone.formatEditUpdate(
      const TextEditingValue(text: '(11) '),
      const TextEditingValue(
        text: '(11)',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    expect(deletion.text, '(1');
  });

  test('moeda brasileira é formatada e convertida sem perda', () {
    final result = AppInputFormatters.currency.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '1234,56'),
    );
    expect(result.text, '1.234,56');
    expect(parseMoney(result.text), 1234.56);
    expect(AppValidators.positiveMoney(result.text), isNull);

    final deletion = AppInputFormatters.currency.formatEditUpdate(
      result,
      const TextEditingValue(text: '1.234,5'),
    );
    expect(deletion.text, '1.234,5');
  });

  test('valida e-mail, nomes e percentuais', () {
    expect(AppValidators.name('João da Silva'), isNull);
    expect(AppValidators.name('12'), isNotNull);
    expect(AppValidators.email('pessoa@example.com'), isNull);
    expect(AppValidators.email('pessoa@'), isNotNull);
    expect(AppValidators.percentage('100'), isNull);
    expect(AppValidators.percentage('100,01'), isNotNull);
  });

  test('token de auditoria rejeita espaços e valores curtos', () {
    expect(
      AppValidators.auditToken('123e4567-e89b-12d3-a456-426614174000'),
      isNull,
    );
    expect(AppValidators.auditToken('token curto'), isNotNull);
    expect(
      AppValidators.auditToken('123e4567-e89b-12d3-a456-426614174000-extra'),
      isNotNull,
    );
    expect(
      AppValidators.auditToken('xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx'),
      isNotNull,
    );
  });

  test('senha exige comprimento, caixa alta, caixa baixa e símbolo', () {
    expect(AppValidators.password('Forte@123'), isNull);
    expect(AppValidators.password('Curta@1'), isNotNull);
    expect(AppValidators.password('semsimboloA1'), isNotNull);
    expect(AppValidators.password('SEM-MINUSCULA1'), isNotNull);
    expect(AppValidators.password('sem-maiuscula1'), isNotNull);
  });

  test('CEP aceita somente oito dígitos e aplica máscara', () {
    final formatted = AppInputFormatters.cep.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '01001abc00099'),
    );
    expect(formatted.text, '01001-000');
    expect(AppValidators.optionalCep(''), isNull);
    expect(AppValidators.optionalCep('01001-000'), isNull);
    expect(AppValidators.optionalCep('01001'), isNotNull);
  });
}
