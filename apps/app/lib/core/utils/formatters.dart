import 'package:intl/intl.dart';

final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
final _date = DateFormat('dd/MM/yyyy', 'pt_BR');

String formatMoney(num value) => _currency.format(value);
String formatDate(DateTime value) => _date.format(value.toLocal());
double parseMoney(String value) {
  var normalized = value.replaceAll(RegExp(r'[^0-9,.-]'), '');
  if (normalized.contains(',')) {
    normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
  }
  return double.parse(normalized);
}
