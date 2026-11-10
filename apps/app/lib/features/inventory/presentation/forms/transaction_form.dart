import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';

Future<bool?> showTransactionForm(
  BuildContext context, {
  required InventarioRepository repository,
  required String inventarioId,
  required String bemId,
  required AcessoPlano access,
}) => showAdaptiveModal<bool>(
  context: context,
  builder: (_) => _TransactionForm(
    repository: repository,
    inventarioId: inventarioId,
    bemId: bemId,
    access: access,
  ),
);

class _TransactionForm extends StatefulWidget {
  const _TransactionForm({
    required this.repository,
    required this.inventarioId,
    required this.bemId,
    required this.access,
  });
  final InventarioRepository repository;
  final String inventarioId;
  final String bemId;
  final AcessoPlano access;

  @override
  State<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<_TransactionForm> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _value = TextEditingController();
  String _kind = 'receita';
  String _category = 'aluguel';
  DateTime _date = DateTime.now();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (!widget.access.podeAdicionarEntrada &&
        widget.access.podeAdicionarSaida) {
      _kind = 'despesa';
      _category = 'outros';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _value.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await widget.repository.criarTransacao({
        'inventario_id': widget.inventarioId,
        'bem_id': widget.bemId,
        'tipo': _kind,
        'categoria': _category,
        'titulo': _title.text.trim(),
        'valor': parseMoney(_value.text),
        'data_transacao': _date.toIso8601String().split('T').first,
      });
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) showMessage(context, 'Não foi possível salvar: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Novo lançamento',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const Text('Adicione receitas ou despesas ao espólio.'),
          const SizedBox(height: 18),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'receita',
                enabled: widget.access.podeAdicionarEntrada,
                label: const Text('+ Receita'),
              ),
              ButtonSegment(
                value: 'despesa',
                enabled: widget.access.podeAdicionarSaida,
                label: const Text('- Despesa'),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (value) => setState(() => _kind = value.first),
          ),
          if (!widget.access.premium) ...[
            const SizedBox(height: 8),
            Text(
              'Entradas: ${widget.access.entradasUsadas} de ${widget.access.limitePorTipo}  •  '
              'Saídas: ${widget.access.saidasUsadas} de ${widget.access.limitePorTipo}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _value,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [AppInputFormatters.currency],
            decoration: const InputDecoration(
              labelText: 'Valor do lançamento',
              prefixText: r'R$ ',
            ),
            validator: AppValidators.positiveMoney,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(160)],
            decoration: const InputDecoration(labelText: 'Descrição'),
            validator: AppValidators.requiredText,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Categoria'),
            items: const [
              DropdownMenuItem(value: 'aluguel', child: Text('Aluguel')),
              DropdownMenuItem(
                value: 'imposto_itcmd_iptu',
                child: Text('Imposto / ITCMD / IPTU'),
              ),
              DropdownMenuItem(
                value: 'manutencao_reforma',
                child: Text('Manutenção / reforma'),
              ),
              DropdownMenuItem(value: 'honorarios', child: Text('Honorários')),
              DropdownMenuItem(
                value: 'condominio_taxas',
                child: Text('Condomínio / taxas'),
              ),
              DropdownMenuItem(value: 'outros', child: Text('Outros')),
            ],
            onChanged: (value) => setState(() => _category = value!),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () async {
              final selected = await showDatePicker(
                context: context,
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
                initialDate: _date,
              );
              if (selected != null) setState(() => _date = selected);
            },
            child: Text('Data: ${formatDate(_date)}'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Salvando...' : 'Salvar lançamento'),
          ),
        ],
      ),
    ),
  );
}
