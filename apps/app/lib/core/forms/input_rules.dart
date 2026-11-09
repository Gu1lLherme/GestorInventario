import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:intl/intl.dart';

abstract final class InputSanitizers {
  static String digits(String? value) =>
      (value ?? '').replaceAll(RegExp(r'\D'), '');

  static String email(String? value) => (value ?? '').trim().toLowerCase();
}

abstract final class AppInputFormatters {
  static final cpf = _DigitMaskFormatter(maxDigits: 11, mask: formatCpfInput);
  static final cep = _DigitMaskFormatter(maxDigits: 8, mask: formatCepInput);
  static final phone = _DigitMaskFormatter(
    maxDigits: 11,
    mask: formatPhoneInput,
  );
  static final currency = _CurrencyInputFormatter();
  static final percentage = _DecimalInputFormatter(
    maxIntegerDigits: 3,
    decimalDigits: 2,
  );
}

abstract final class AppValidators {
  static const auditTokenLength = 36;

  static String? requiredText(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obrigatório.' : null;

  static String? name(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return 'Informe o nome.';
    if (normalized.length < 3) return 'Use ao menos 3 caracteres.';
    if (!RegExp(
      r"^[\p{L}][\p{L}\s.'’-]*$",
      unicode: true,
    ).hasMatch(normalized)) {
      return 'Use apenas letras e sinais válidos.';
    }
    return null;
  }

  static String? email(String? value) {
    final normalized = InputSanitizers.email(value);
    if (normalized.isEmpty) return 'Informe o e-mail.';
    return _isEmail(normalized) ? null : 'E-mail inválido.';
  }

  static String? optionalEmail(String? value) {
    final normalized = InputSanitizers.email(value);
    if (normalized.isEmpty) return null;
    return _isEmail(normalized) ? null : 'E-mail inválido.';
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.length < 8 ||
        !RegExp(r'[a-z]').hasMatch(password) ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[^A-Za-z0-9\s]').hasMatch(password)) {
      return 'Use 8+ caracteres, com maiúscula, minúscula e símbolo.';
    }
    return null;
  }

  static String? auditToken(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return 'Informe o token.';
    if (normalized.length != auditTokenLength ||
        !RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          caseSensitive: false,
        ).hasMatch(normalized)) {
      return 'Token de auditoria inválido.';
    }
    return null;
  }

  static String? cpf(String? value) => _cpf(value, required: true);

  static String? optionalCpf(String? value) => _cpf(value, required: false);

  static String? optionalPhone(String? value) {
    final digits = InputSanitizers.digits(value);
    if (digits.isEmpty) return null;
    return digits.length == 10 || digits.length == 11
        ? null
        : 'Informe um telefone com DDD.';
  }

  static String? optionalCep(String? value) {
    final digits = InputSanitizers.digits(value);
    if (digits.isEmpty) return null;
    return digits.length == 8 ? null : 'Informe um CEP com 8 dígitos.';
  }

  static String? positiveMoney(String? value) {
    try {
      return parseMoney(value ?? '') > 0
          ? null
          : 'Informe um valor maior que zero.';
    } on FormatException {
      return 'Valor inválido.';
    }
  }

  static String? percentage(String? value) {
    final normalized = (value ?? '').trim().replaceAll(',', '.');
    if (normalized.isEmpty) return 'Informe o percentual.';
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed < 0 || parsed > 100) {
      return 'Use um percentual entre 0 e 100.';
    }
    return null;
  }

  static bool _isEmail(String value) => RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$',
    caseSensitive: false,
  ).hasMatch(value);

  static String? _cpf(String? value, {required bool required}) {
    final digits = InputSanitizers.digits(value);
    if (digits.isEmpty) return required ? 'Informe o CPF.' : null;
    if (!isValidCpf(digits)) return 'CPF inválido.';
    return null;
  }
}

bool isValidCpf(String value) {
  final digits = InputSanitizers.digits(value);
  if (digits.length != 11 || RegExp(r'^(\d)\1{10}$').hasMatch(digits)) {
    return false;
  }
  final numbers = digits.split('').map(int.parse).toList();
  int checkDigit(int length) {
    var sum = 0;
    for (var index = 0; index < length; index++) {
      sum += numbers[index] * (length + 1 - index);
    }
    final remainder = 11 - (sum % 11);
    return remainder >= 10 ? 0 : remainder;
  }

  return numbers[9] == checkDigit(9) && numbers[10] == checkDigit(10);
}

String formatCpfInput(String? value) {
  final digits = InputSanitizers.digits(value);
  final limited = digits.substring(0, math.min(11, digits.length));
  if (limited.length <= 3) return limited;
  if (limited.length <= 6) {
    return '${limited.substring(0, 3)}.${limited.substring(3)}';
  }
  if (limited.length <= 9) {
    return '${limited.substring(0, 3)}.${limited.substring(3, 6)}.${limited.substring(6)}';
  }
  return '${limited.substring(0, 3)}.${limited.substring(3, 6)}.${limited.substring(6, 9)}-${limited.substring(9)}';
}

String formatPhoneInput(String? value) {
  final digits = InputSanitizers.digits(value);
  final limited = digits.substring(0, math.min(11, digits.length));
  if (limited.isEmpty) return '';
  if (limited.length < 3) return '($limited';
  final area = limited.substring(0, 2);
  final number = limited.substring(2);
  final prefixLength = limited.length == 11 ? 5 : 4;
  if (number.length <= prefixLength) return '($area) $number';
  return '($area) ${number.substring(0, prefixLength)}-${number.substring(prefixLength)}';
}

String formatCepInput(String? value) {
  final digits = InputSanitizers.digits(value);
  final limited = digits.substring(0, math.min(8, digits.length));
  if (limited.length <= 5) return limited;
  return '${limited.substring(0, 5)}-${limited.substring(5)}';
}

String formatCurrencyInput(num? value) => value == null
    ? ''
    : NumberFormat.decimalPatternDigits(
        locale: 'pt_BR',
        decimalDigits: 2,
      ).format(value);

class _DigitMaskFormatter extends TextInputFormatter {
  _DigitMaskFormatter({required this.maxDigits, required this.mask});

  final int maxDigits;
  final String Function(String) mask;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var rawDigits = InputSanitizers.digits(newValue.text);
    final oldDigits = InputSanitizers.digits(oldValue.text);
    if (newValue.text.length < oldValue.text.length &&
        rawDigits == oldDigits &&
        rawDigits.isNotEmpty) {
      final cursor = math.max(0, newValue.selection.baseOffset);
      final digitsBeforeCursor = InputSanitizers.digits(
        newValue.text.substring(0, math.min(cursor, newValue.text.length)),
      ).length;
      final removalIndex = math.max(0, digitsBeforeCursor - 1);
      rawDigits = rawDigits.replaceRange(removalIndex, removalIndex + 1, '');
    }
    final digits = rawDigits.substring(
      0,
      math.min(maxDigits, rawDigits.length),
    );
    final formatted = mask(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _CurrencyInputFormatter extends TextInputFormatter {
  final NumberFormat _integerFormat = NumberFormat.decimalPattern('pt_BR');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final filtered = newValue.text.replaceAll(RegExp(r'[^0-9,.]'), '');
    if (filtered.isEmpty) return const TextEditingValue();

    var hasDecimalSeparator = false;
    var integerSource = filtered;
    var decimalSource = '';
    final commaIndex = filtered.lastIndexOf(',');
    final dotIndex = filtered.lastIndexOf('.');
    if (commaIndex >= 0) {
      hasDecimalSeparator = true;
      integerSource = filtered.substring(0, commaIndex);
      decimalSource = filtered.substring(commaIndex + 1);
    } else if (dotIndex >= 0 &&
        filtered.indexOf('.') == dotIndex &&
        filtered.length - dotIndex - 1 <= 2) {
      hasDecimalSeparator = true;
      integerSource = filtered.substring(0, dotIndex);
      decimalSource = filtered.substring(dotIndex + 1);
    }

    final integerDigits = InputSanitizers.digits(integerSource);
    final integerValue = int.tryParse(integerDigits) ?? 0;
    final decimalDigits = InputSanitizers.digits(
      decimalSource,
    ).substring(0, math.min(2, InputSanitizers.digits(decimalSource).length));
    final formatted = StringBuffer(_integerFormat.format(integerValue));
    if (hasDecimalSeparator) {
      formatted
        ..write(',')
        ..write(decimalDigits);
    }
    final text = formatted.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _DecimalInputFormatter extends TextInputFormatter {
  _DecimalInputFormatter({
    required this.maxIntegerDigits,
    required this.decimalDigits,
  });

  final int maxIntegerDigits;
  final int decimalDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = newValue.text.replaceAll('.', ',');
    final match = RegExp('^\\d{0,$maxIntegerDigits}(?:,\\d{0,$decimalDigits})?')
        .firstMatch(normalized);
    final formatted = match?.group(0) ?? '';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
