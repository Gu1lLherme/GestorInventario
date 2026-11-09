import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/forms/form_options.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';

Future<bool?> showAssetForm(
  BuildContext context, {
  required InventarioRepository repository,
  required String inventarioId,
  Bem? bem,
}) => showAdaptiveModal<bool>(
  context: context,
  builder: (_) =>
      _AssetForm(repository: repository, inventarioId: inventarioId, bem: bem),
);

class _AssetForm extends StatefulWidget {
  const _AssetForm({
    required this.repository,
    required this.inventarioId,
    this.bem,
  });
  final InventarioRepository repository;
  final String inventarioId;
  final Bem? bem;

  @override
  State<_AssetForm> createState() => _AssetFormState();
}

class _AssetFormState extends State<_AssetForm> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _description;
  late final TextEditingController _identification;
  late final TextEditingController _value;
  late final TextEditingController _notes;
  late String _nature;
  late String _type;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final item = widget.bem;
    _description = TextEditingController(text: item?.descricao);
    _identification = TextEditingController(text: item?.identificacao);
    _value = TextEditingController(text: formatCurrencyInput(item?.valor));
    _notes = TextEditingController(text: item?.observacoes);
    _nature = item?.natureza ?? 'ativo';
    _type = item?.tipo ?? 'imovel';
  }

  @override
  void dispose() {
    _description.dispose();
    _identification.dispose();
    _value.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    final values = {
      'inventario_id': widget.inventarioId,
      'natureza': _nature,
      'tipo': _type,
      'descricao': _description.text.trim(),
      'identificacao': _identification.text.trim().isEmpty
          ? null
          : _identification.text.trim(),
      'valor': parseMoney(_value.text),
      'observacoes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    };
    try {
      if (widget.bem == null) {
        await widget.repository.criarBem(values);
      } else {
        await widget.repository.atualizarBem(widget.bem!.id, values);
      }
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
            widget.bem == null
                ? 'Novo item do espólio'
                : 'Editar item do espólio',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 18),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ativo', label: Text('Bem / Ativo')),
              ButtonSegment(value: 'passivo', label: Text('Dívida / Passivo')),
            ],
            selected: {_nature},
            onSelectionChanged: (value) =>
                setState(() => _nature = value.first),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Categoria'),
            items: assetTypes.entries
                .map(
                  (entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _type = value!),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _description,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(160)],
            decoration: const InputDecoration(
              labelText: 'Nome de identificação',
            ),
            validator: AppValidators.requiredText,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _value,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [AppInputFormatters.currency],
            decoration: const InputDecoration(
              labelText: 'Valor estimado',
              prefixText: r'R$ ',
            ),
            validator: AppValidators.positiveMoney,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _identification,
            inputFormatters: [LengthLimitingTextInputFormatter(80)],
            decoration: const InputDecoration(
              labelText: 'Matrícula ou registro (opcional)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLines: 3,
            inputFormatters: [LengthLimitingTextInputFormatter(1000)],
            decoration: const InputDecoration(labelText: 'Observações'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Salvando...' : 'Salvar no espólio'),
          ),
        ],
      ),
    ),
  );
}
