import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/forms/forms.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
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
        'cpf_falecido': InputSanitizers.digits(_cpf.text),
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
    body: SafeArea(
      child: Form(
        key: _key,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final expanded = AppBreakpoints.isExpanded(constraints.maxWidth);
            final content = Column(
              children: [
                if (!expanded)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: LinearProgressIndicator(value: (_step + 1) / 3),
                  ),
                Expanded(
                  child: ScreenBody(
                    maxWidth: 720,
                    children: [
                      PageHeader(
                        title: 'Novo inventário',
                        subtitle: 'Complete as informações essenciais para iniciar a gestão.',
                        actions: [
                          TextButton.icon(
                            onPressed: () => context.go('/meus-inventarios'),
                            icon: const Icon(Icons.close),
                            label: const Text('Cancelar'),
                          ),
                        ],
                      ),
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
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(120),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Nome do falecido',
                          ),
                          validator: AppValidators.name,
                        ),
                        TextFormField(
                          controller: _cpf,
                          keyboardType: TextInputType.number,
                          inputFormatters: [AppInputFormatters.cpf],
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'CPF do falecido',
                            hintText: '000.000.000-00',
                          ),
                          validator: AppValidators.cpf,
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
                          onChanged: (value) =>
                              setState(() => _regime = value!),
                        ),
                      ],
                      if (_step == 1) ...[
                        const Text(
                          'Cadastre o primeiro participante. Outros poderão ser adicionados depois.',
                        ),
                        TextFormField(
                          controller: _heir,
                          textCapitalization: TextCapitalization.words,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(120),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Nome do familiar',
                          ),
                          validator: AppValidators.name,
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
                          onChanged: (value) =>
                              setState(() => _kinship = value!),
                        ),
                      ],
                      if (_step == 2) ...[
                        const Text(
                          'Registre um ativo inicial para compor o acervo patrimonial.',
                        ),
                        TextFormField(
                          controller: _asset,
                          textCapitalization: TextCapitalization.sentences,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(160),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Descrição do bem',
                          ),
                          validator: AppValidators.requiredText,
                        ),
                        DropdownButtonFormField<String>(
                          initialValue: _assetType,
                          decoration: const InputDecoration(
                            labelText: 'Categoria',
                          ),
                          items: assetTypes.entries
                              .where(
                                (entry) => entry.key != 'divida_financiamento',
                              )
                              .map(
                                (entry) => DropdownMenuItem(
                                  value: entry.key,
                                  child: Text(entry.value),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _assetType = value!),
                        ),
                        TextFormField(
                          controller: _value,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [AppInputFormatters.currency],
                          decoration: const InputDecoration(
                            labelText: 'Valor estimado',
                            prefixText: r'R$ ',
                          ),
                          validator: AppValidators.positiveMoney,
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
            );
            if (!expanded) return content;
            return Row(
              children: [
                SizedBox(width: 320, child: _stepSidebar(context)),
                const VerticalDivider(width: 1, color: AppColors.border),
                Expanded(child: content),
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _stepSidebar(BuildContext context) => ColoredBox(
    color: AppColors.neutral,
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandLogo(size: 72),
          const SizedBox(height: 28),
          Text(
            'Estruture o espólio',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Três etapas para começar com segurança e transparência.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 36),
          for (var index = 0; index < 3; index++) ...[
            Row(
              children: [
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AppMotion.fast,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: index <= _step
                        ? AppColors.secondary
                        : Colors.white12,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    ['Dados do espólio', 'Família', 'Primeiro bem'][index],
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: index == _step ? Colors.white : Colors.white60,
                    ),
                  ),
                ),
              ],
            ),
            if (index < 2)
              Container(
                margin: const EdgeInsets.only(left: 15),
                width: 2,
                height: 28,
                color: index < _step ? AppColors.secondary : Colors.white12,
              ),
          ],
        ],
      ),
    ),
  );
}
