import 'package:flutter/material.dart';
import 'package:frontend/core/utils/formatters.dart';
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
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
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
    _value = TextEditingController(
      text: item == null
          ? ''
          : item.valor.toStringAsFixed(2).replaceAll('.', ','),
    );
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
            decoration: const InputDecoration(
              labelText: 'Nome de identificação',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Informe uma descrição.'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _value,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Valor estimado',
              prefixText: r'R$ ',
            ),
            validator: (value) {
              try {
                return parseMoney(value ?? '') > 0
                    ? null
                    : 'Informe um valor maior que zero.';
              } catch (_) {
                return 'Valor inválido.';
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _identification,
            decoration: const InputDecoration(
              labelText: 'Matrícula ou registro (opcional)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLines: 3,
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
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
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
    _cpf = TextEditingController(text: item?.cpf);
    _email = TextEditingController(text: item?.email);
    _phone = TextEditingController(text: item?.telefone);
    _share = TextEditingController(text: item?.percentualPartilha.toString());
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
      'cpf': _cpf.text.trim().isEmpty ? null : _cpf.text.trim(),
      'email': _email.text.trim().isEmpty ? null : _email.text.trim(),
      'telefone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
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
            decoration: const InputDecoration(labelText: 'Nome completo'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Informe o nome.'
                : null,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _cpf,
            decoration: const InputDecoration(labelText: 'CPF'),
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
          TextField(
            controller: _share,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Percentual da partilha',
              suffixText: '%',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'E-mail'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Telefone'),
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
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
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
            decoration: const InputDecoration(
              labelText: 'Valor do lançamento',
              prefixText: r'R$ ',
            ),
            validator: (value) {
              try {
                return parseMoney(value ?? '') > 0 ? null : 'Informe o valor.';
              } catch (_) {
                return 'Valor inválido.';
              }
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Descrição'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Informe uma descrição.'
                : null,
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
