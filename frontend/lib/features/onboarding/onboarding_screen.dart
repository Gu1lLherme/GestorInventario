import 'package:flutter/material.dart';
import 'package:frontend/core/utils/formatters.dart';
import 'package:frontend/core/widgets/app_widgets.dart';
import 'package:frontend/features/inventory/forms.dart';
import 'package:frontend/repositories/inventario_repository.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.repository});
  final InventarioRepository repository;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _key = GlobalKey<FormState>();
  final _deceased = TextEditingController();
  final _cpf = TextEditingController();
  final _heir = TextEditingController();
  final _asset = TextEditingController();
  final _value = TextEditingController();
  DateTime _death = DateTime.now();
  String _regime = 'comunhao_parcial';
  String _kinship = 'filho';
  String _assetType = 'imovel';
  int _step = 0;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [_deceased, _cpf, _heir, _asset, _value]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _next() async {
    if (!_key.currentState!.validate()) return;
    if (_step < 2) return setState(() => _step++);
    setState(() => _busy = true);
    try {
      final inventory = await widget.repository.criarInventario({
        'nome_falecido': _deceased.text.trim(),
        'cpf_falecido': _cpf.text.trim(),
        'data_obito': _death.toIso8601String().split('T').first,
        'regime_bens': _regime,
        'status_pagamento': true,
        'onboarding_concluido': false,
      });
      await widget.repository.criarHerdeiro({
        'inventario_id': inventory.id,
        'nome': _heir.text.trim(),
        'parentesco': _kinship,
        'papel_espolio': 'herdeiro',
        'percentual_partilha': 100,
      });
      await widget.repository.criarBem({
        'inventario_id': inventory.id,
        'natureza': 'ativo',
        'tipo': _assetType,
        'descricao': _asset.text.trim(),
        'valor': parseMoney(_value.text),
      });
      await widget.repository.atualizarInventario(inventory.id, {
        'onboarding_concluido': true,
      });
      if (mounted) context.go('/inventario/${inventory.id}/home');
    } catch (error) {
      if (mounted) showMessage(context, 'Não foi possível concluir: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Novo Inventário')),
    body: SafeArea(
      child: Form(
        key: _key,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LinearProgressIndicator(value: (_step + 1) / 3),
            ),
            Expanded(
              child: ScreenBody(
                children: [
                  Text(
                    'Etapa ${_step + 1} de 3',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Text(
                    ['Dados do Espólio', 'Família', 'Primeiro Bem'][_step],
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (_step == 0) ...[
                    const Text(
                      'Inicie a estrutura de partilha com transparência e calma.',
                    ),
                    TextFormField(
                      controller: _deceased,
                      decoration: const InputDecoration(
                        labelText: 'Nome do falecido',
                      ),
                      validator: _required,
                    ),
                    TextFormField(
                      controller: _cpf,
                      decoration: const InputDecoration(
                        labelText: 'CPF do falecido',
                      ),
                      validator: _required,
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        final value = await showDatePicker(
                          context: context,
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                          initialDate: _death,
                        );
                        if (value != null) setState(() => _death = value);
                      },
                      child: Text('Data do óbito: ${formatDate(_death)}'),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _regime,
                      decoration: const InputDecoration(
                        labelText: 'Regime de bens',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'comunhao_parcial',
                          child: Text('Comunhão parcial'),
                        ),
                        DropdownMenuItem(
                          value: 'comunhao_universal',
                          child: Text('Comunhão universal'),
                        ),
                        DropdownMenuItem(
                          value: 'separacao_total',
                          child: Text('Separação total'),
                        ),
                        DropdownMenuItem(
                          value: 'separacao_obrigatoria',
                          child: Text('Separação obrigatória'),
                        ),
                        DropdownMenuItem(
                          value: 'uniao_estavel',
                          child: Text('União estável'),
                        ),
                      ],
                      onChanged: (value) => setState(() => _regime = value!),
                    ),
                  ],
                  if (_step == 1) ...[
                    const Text(
                      'Cadastre o primeiro participante. Outros poderão ser adicionados depois.',
                    ),
                    TextFormField(
                      controller: _heir,
                      decoration: const InputDecoration(
                        labelText: 'Nome do familiar',
                      ),
                      validator: _required,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _kinship,
                      decoration: const InputDecoration(
                        labelText: 'Parentesco',
                      ),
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
                  ],
                  if (_step == 2) ...[
                    const Text(
                      'Registre um ativo inicial para compor o acervo patrimonial.',
                    ),
                    TextFormField(
                      controller: _asset,
                      decoration: const InputDecoration(
                        labelText: 'Descrição do bem',
                      ),
                      validator: _required,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _assetType,
                      decoration: const InputDecoration(labelText: 'Categoria'),
                      items: assetTypes.entries
                          .where((entry) => entry.key != 'divida_financiamento')
                          .map(
                            (entry) => DropdownMenuItem(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _assetType = value!),
                    ),
                    TextFormField(
                      controller: _value,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Valor estimado',
                        prefixText: r'R$ ',
                      ),
                      validator: (value) {
                        try {
                          return parseMoney(value ?? '') > 0
                              ? null
                              : 'Informe o valor.';
                        } catch (_) {
                          return 'Valor inválido.';
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _step--),
                        child: const Text('Voltar'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _busy ? null : _next,
                      child: Text(
                        _busy
                            ? 'Salvando...'
                            : _step == 2
                            ? 'Concluir cadastro'
                            : 'Salvar e avançar',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obrigatório.' : null;
}
