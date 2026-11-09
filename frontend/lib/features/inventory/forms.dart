import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/core/forms/input_rules.dart';
import 'package:frontend/core/utils/formatters.dart';
import 'package:frontend/core/widgets/adaptive_layout.dart';
import 'package:frontend/core/widgets/app_widgets.dart';
import 'package:frontend/models/models.dart';
import 'package:frontend/repositories/inventario_repository.dart';

const assetTypes = <String, String>{
  'imovel': 'Imóvel',
  'veiculo': 'Veículo',
  'conta_bancaria': 'Conta bancária',
  'investimento': 'Investimento',
  'empresa': 'Empresa',
  'divida_financiamento': 'Dívida / financiamento',
  'outros': 'Outros',
};

const kinshipTypes = <String, String>{
  'conjuge': 'Cônjuge',
  'filho': 'Filho',
  'filha': 'Filha',
  'pai': 'Pai',
  'mae': 'Mãe',
  'irmao': 'Irmão',
  'irma': 'Irmã',
  'neto': 'Neto',
  'neta': 'Neta',
  'outro': 'Outro',
};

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

Future<bool?> showTransactionForm(
  BuildContext context, {
  required InventarioRepository repository,
  required String inventarioId,
  required String bemId,
}) => showAdaptiveModal<bool>(
  context: context,
  builder: (_) => _TransactionForm(
    repository: repository,
    inventarioId: inventarioId,
    bemId: bemId,
  ),
);

class _TransactionForm extends StatefulWidget {
  const _TransactionForm({
    required this.repository,
    required this.inventarioId,
    required this.bemId,
  });
  final InventarioRepository repository;
  final String inventarioId;
  final String bemId;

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
            segments: const [
              ButtonSegment(value: 'receita', label: Text('+ Receita')),
              ButtonSegment(value: 'despesa', label: Text('- Despesa')),
            ],
            selected: {_kind},
            onSelectionChanged: (value) => setState(() => _kind = value.first),
          ),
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
