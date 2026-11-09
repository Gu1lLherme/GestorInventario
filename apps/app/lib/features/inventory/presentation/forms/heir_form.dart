import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/forms/form_options.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';

Future<bool?> showHeirForm(
  BuildContext context, {
  required InventarioRepository repository,
  required String inventarioId,
  Herdeiro? herdeiro,
}) => showAdaptiveModal<bool>(
  context: context,
  builder: (_) => _HeirForm(
    repository: repository,
    inventarioId: inventarioId,
    herdeiro: herdeiro,
  ),
);

class _HeirForm extends StatefulWidget {
  const _HeirForm({
    required this.repository,
    required this.inventarioId,
    this.herdeiro,
  });
  final InventarioRepository repository;
  final String inventarioId;
  final Herdeiro? herdeiro;

  @override
  State<_HeirForm> createState() => _HeirFormState();
}

class _HeirFormState extends State<_HeirForm> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _cpf;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _share;
  late String _kinship;
  late String _role;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final item = widget.herdeiro;
    _name = TextEditingController(text: item?.nome);
    _cpf = TextEditingController(text: formatCpfInput(item?.cpf));
    _email = TextEditingController(text: item?.email);
    _phone = TextEditingController(text: formatPhoneInput(item?.telefone));
    _share = TextEditingController(
      text: item == null
          ? ''
          : item.percentualPartilha.toString().replaceAll('.', ','),
    );
    _kinship = item?.parentesco ?? 'filho';
    _role = item?.papelEspolio ?? 'herdeiro';
  }

  @override
  void dispose() {
    for (final controller in [_name, _cpf, _email, _phone, _share]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    final values = {
      'inventario_id': widget.inventarioId,
      'nome': _name.text.trim(),
      'cpf': _cpf.text.trim().isEmpty
          ? null
          : InputSanitizers.digits(_cpf.text),
      'email': _email.text.trim().isEmpty
          ? null
          : InputSanitizers.email(_email.text),
      'telefone': _phone.text.trim().isEmpty
          ? null
          : InputSanitizers.digits(_phone.text),
      'parentesco': _kinship,
      'papel_espolio': _role,
      'percentual_partilha':
          double.tryParse(_share.text.replaceAll(',', '.')) ?? 0,
    };
    try {
      if (widget.herdeiro == null) {
        await widget.repository.criarHerdeiro(values);
      } else {
        await widget.repository.atualizarHerdeiro(widget.herdeiro!.id, values);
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
            widget.herdeiro == null ? 'Adicionar familiar' : 'Editar familiar',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(120)],
            decoration: const InputDecoration(labelText: 'Nome completo'),
            validator: AppValidators.name,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _cpf,
            keyboardType: TextInputType.number,
            inputFormatters: [AppInputFormatters.cpf],
            decoration: const InputDecoration(
              labelText: 'CPF',
              hintText: '000.000.000-00',
            ),
            validator: AppValidators.optionalCpf,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _kinship,
            decoration: const InputDecoration(labelText: 'Parentesco'),
            items: kinshipTypes.entries
                .map(
                  (entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _kinship = value!),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Papel no espólio'),
            items: const [
              DropdownMenuItem(
                value: 'inventariante',
                child: Text('Inventariante'),
              ),
              DropdownMenuItem(
                value: 'conjuge_meeiro',
                child: Text('Cônjuge meeiro'),
              ),
              DropdownMenuItem(value: 'herdeiro', child: Text('Herdeiro')),
            ],
            onChanged: (value) => setState(() => _role = value!),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _share,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [AppInputFormatters.percentage],
            decoration: const InputDecoration(
              labelText: 'Percentual da partilha',
              suffixText: '%',
            ),
            validator: AppValidators.percentage,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'E-mail'),
            validator: AppValidators.optionalEmail,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [AppInputFormatters.phone],
            decoration: const InputDecoration(
              labelText: 'Telefone',
              hintText: '(00) 00000-0000',
            ),
            validator: AppValidators.optionalPhone,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Salvando...' : 'Salvar familiar'),
          ),
        ],
      ),
    ),
  );
}
