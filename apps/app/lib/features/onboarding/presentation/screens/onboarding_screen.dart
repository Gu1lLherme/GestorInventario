import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/onboarding/domain/onboarding_drafts.dart';
import 'package:gestor_inventario_app/features/onboarding/presentation/widgets/onboarding_steps.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.repository});

  final InventarioRepository repository;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _estateFormKey = GlobalKey<FormState>();
  final _familyFormKey = GlobalKey<FormState>();
  final _deceased = TextEditingController();
  final _deceasedCpf = TextEditingController();
  final _inventorName = TextEditingController();
  final _inventorCpf = TextEditingController();
  final _family = <OnboardingFamilyDraft>[];
  final _assets = <OnboardingAssetDraft>[];
  DateTime _death = DateTime.now();
  String _regime = 'comunhao_parcial';
  int _step = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final metadata = widget.repository.currentUser?.userMetadata;
    final displayName = metadata?['display_name']?.toString().trim();
    final legacyName = metadata?['nome']?.toString().trim();
    final metadataName = displayName?.isNotEmpty == true
        ? displayName
        : legacyName;
    if (metadataName != null && metadataName.isNotEmpty) {
      _inventorName.text = metadataName;
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _deceased,
      _deceasedCpf,
      _inventorName,
      _inventorCpf,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _next() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_step == 0) {
      if (!_estateFormKey.currentState!.validate()) return;
      return setState(() => _step = 1);
    }
    if (_step == 1) {
      if (!_familyFormKey.currentState!.validate()) return;
      return setState(() => _step = 2);
    }
    if (_assets.isEmpty) {
      showMessage(context, 'Adicione ao menos um bem antes de concluir.');
      return;
    }
    await _complete();
  }

  Future<void> _complete() async {
    setState(() => _busy = true);
    try {
      final inventory = await widget.repository.criarInventario({
        'nome_falecido': _deceased.text.trim(),
        'cpf_falecido': InputSanitizers.digits(_deceasedCpf.text),
        'data_obito': _death.toIso8601String().split('T').first,
        'regime_bens': _regime,
        'status_pagamento': true,
        'onboarding_concluido': false,
      });
      await widget.repository.criarHerdeiro({
        'inventario_id': inventory.id,
        'nome': _inventorName.text.trim(),
        'cpf': InputSanitizers.digits(_inventorCpf.text),
        'parentesco': 'outro',
        'papel_espolio': 'inventariante',
        'percentual_partilha': 0,
      });
      for (final member in _family) {
        await widget.repository.criarHerdeiro(member.toValues(inventory.id));
      }
      for (final asset in _assets) {
        await widget.repository.criarBem(asset.toValues(inventory.id));
      }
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
                  maxWidth: 820,
                  children: [
                    const PageHeader(
                      title: 'Novo inventário',
                      subtitle: 'Complete as informações essenciais para iniciar a gestão.',
                    ),
                    Text(
                      'Etapa ${_step + 1} de 3',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      ['Dados do Espólio', 'Família', 'Bens'][_step],
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    _currentStep(),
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
                          onPressed: _busy
                              ? null
                              : () => setState(() => _step--),
                          child: const Text('Voltar'),
                        ),
                      ),
                    if (_step > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _busy ? null : _next,
                        child: _busy
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _step == 2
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
  );

  Widget _currentStep() => switch (_step) {
    0 => Form(
      key: _estateFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Inicie a estrutura de partilha com transparência e calma.',
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _deceased,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            inputFormatters: [LengthLimitingTextInputFormatter(120)],
            decoration: const InputDecoration(labelText: 'Nome do falecido'),
            validator: AppValidators.name,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _deceasedCpf,
            keyboardType: TextInputType.number,
            inputFormatters: [AppInputFormatters.cpf],
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'CPF do falecido',
              hintText: '000.000.000-00',
            ),
            validator: AppValidators.cpf,
          ),
          const SizedBox(height: AppSpacing.sm),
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
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _regime,
            decoration: const InputDecoration(labelText: 'Regime de bens'),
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
      ),
    ),
    1 => Form(
      key: _familyFormKey,
      child: OnboardingFamilyStep(
        inventorName: _inventorName,
        inventorCpf: _inventorCpf,
        family: _family,
        onFamilyAdded: (member) => setState(() => _family.add(member)),
        onFamilyRemoved: (index) => setState(() => _family.removeAt(index)),
      ),
    ),
    _ => OnboardingAssetStep(
      assets: _assets,
      onAssetAdded: (asset) => setState(() => _assets.add(asset)),
      onAssetRemoved: (index) => setState(() => _assets.removeAt(index)),
    ),
  };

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
                    ['Dados do espólio', 'Família', 'Bens'][index],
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
