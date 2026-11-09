import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/forms/form_options.dart';
import 'package:gestor_inventario_app/features/onboarding/data/cep_service.dart';
import 'package:gestor_inventario_app/features/onboarding/domain/onboarding_drafts.dart';
import 'package:lucide_icons/lucide_icons.dart';

class OnboardingFamilyStep extends StatelessWidget {
  const OnboardingFamilyStep({
    super.key,
    required this.inventorName,
    required this.inventorCpf,
    required this.family,
    required this.onFamilyAdded,
    required this.onFamilyRemoved,
  });

  final TextEditingController inventorName;
  final TextEditingController inventorCpf;
  final List<OnboardingFamilyDraft> family;
  final ValueChanged<OnboardingFamilyDraft> onFamilyAdded;
  final ValueChanged<int> onFamilyRemoved;

  Future<void> _addFamily(BuildContext context) async {
    final draft = await showAdaptiveModal<OnboardingFamilyDraft>(
      context: context,
      builder: (_) => const _OnboardingFamilyForm(),
    );
    if (draft != null) onFamilyAdded(draft);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Comece pelo inventariante e inclua os familiares que já estiverem definidos.',
      ),
      const SizedBox(height: AppSpacing.lg),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.userCheck, color: AppColors.secondary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Inventariante',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: inventorName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(120)],
              decoration: const InputDecoration(
                labelText: 'Nome do inventariante',
              ),
              validator: AppValidators.name,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: inventorCpf,
              keyboardType: TextInputType.number,
              inputFormatters: [AppInputFormatters.cpf],
              decoration: const InputDecoration(
                labelText: 'CPF do inventariante',
                hintText: '000.000.000-00',
              ),
              validator: AppValidators.cpf,
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      Row(
        children: [
          Expanded(
            child: Text(
              'Familiares (${family.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => _addFamily(context),
            icon: const Icon(LucideIcons.userPlus),
            label: const Text('Adicionar familiar'),
          ),
        ],
      ),
      if (family.isEmpty) ...[
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Você pode adicionar herdeiros agora ou continuar apenas com o inventariante.',
        ),
      ],
      if (family.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.sm),
        for (final (index, item) in family.indexed) ...[
          Card(
            child: ListTile(
              leading: const Icon(LucideIcons.users),
              title: Text(item.name),
              subtitle: Text(
                [
                  kinshipTypes[item.kinship] ?? item.kinship,
                  if (item.cpf != null) formatCpfInput(item.cpf),
                  if (item.phone != null) formatPhoneInput(item.phone),
                ].join(' • '),
              ),
              trailing: IconButton(
                tooltip: 'Remover familiar',
                onPressed: () => onFamilyRemoved(index),
                icon: const Icon(LucideIcons.trash2),
              ),
            ),
          ),
          if (index < family.length - 1) const SizedBox(height: AppSpacing.xs),
        ],
      ],
    ],
  );
}

class _OnboardingFamilyForm extends StatefulWidget {
  const _OnboardingFamilyForm();

  @override
  State<_OnboardingFamilyForm> createState() => _OnboardingFamilyFormState();
}

class _OnboardingFamilyFormState extends State<_OnboardingFamilyForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _cpf = TextEditingController();
  final _phone = TextEditingController();
  String _kinship = 'filho';

  @override
  void dispose() {
    _name.dispose();
    _cpf.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      OnboardingFamilyDraft(
        name: _name.text.trim(),
        cpf: _cpf.text.trim().isEmpty
            ? null
            : InputSanitizers.digits(_cpf.text),
        kinship: _kinship,
        phone: _phone.text.trim().isEmpty
            ? null
            : InputSanitizers.digits(_phone.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Adicionar familiar',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: 'Fechar',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(LucideIcons.x),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            inputFormatters: [LengthLimitingTextInputFormatter(120)],
            decoration: const InputDecoration(labelText: 'Nome*'),
            validator: AppValidators.name,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _cpf,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [AppInputFormatters.cpf],
            decoration: const InputDecoration(
              labelText: 'CPF (opcional)',
              hintText: '000.000.000-00',
            ),
            validator: AppValidators.optionalCpf,
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _kinship,
            decoration: const InputDecoration(labelText: 'Parentesco*'),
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
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [AppInputFormatters.phone],
            decoration: const InputDecoration(
              labelText: 'WhatsApp (opcional)',
              hintText: '(00) 00000-0000',
            ),
            validator: AppValidators.optionalPhone,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(LucideIcons.check),
            label: const Text('Salvar familiar'),
          ),
        ],
      ),
    ),
  );
}

class OnboardingAssetStep extends StatefulWidget {
  const OnboardingAssetStep({
    super.key,
    required this.assets,
    required this.onAssetAdded,
    required this.onAssetRemoved,
    this.cepService,
  });

  final List<OnboardingAssetDraft> assets;
  final ValueChanged<OnboardingAssetDraft> onAssetAdded;
  final ValueChanged<int> onAssetRemoved;
  final CepService? cepService;

  @override
  State<OnboardingAssetStep> createState() => _OnboardingAssetStepState();
}

class _OnboardingAssetStepState extends State<OnboardingAssetStep> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _value = TextEditingController();
  final _cep = TextEditingController();
  final _street = TextEditingController();
  final _number = TextEditingController();
  final _complement = TextEditingController();
  final _neighborhood = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  late final CepService _cepService;
  late final bool _ownsCepService;
  String _type = 'imovel';
  bool _lookingUpCep = false;

  @override
  void initState() {
    super.initState();
    _ownsCepService = widget.cepService == null;
    _cepService = widget.cepService ?? CepService();
  }

  @override
  void dispose() {
    for (final controller in [
      _description,
      _value,
      _cep,
      _street,
      _number,
      _complement,
      _neighborhood,
      _city,
      _state,
    ]) {
      controller.dispose();
    }
    if (_ownsCepService) _cepService.close();
    super.dispose();
  }

  Future<void> _lookupCep() async {
    final error = AppValidators.optionalCep(_cep.text);
    if (error != null || _cep.text.trim().isEmpty) {
      showMessage(context, error ?? 'Informe o CEP.');
      return;
    }
    setState(() => _lookingUpCep = true);
    try {
      final address = await _cepService.lookup(
        InputSanitizers.digits(_cep.text),
      );
      _cep.text = formatCepInput(address.cep);
      _street.text = address.street;
      _complement.text = address.complement;
      _neighborhood.text = address.neighborhood;
      _city.text = address.city;
      _state.text = address.state;
      if (mounted) showMessage(context, 'Endereço preenchido pelo CEP.');
    } on CepLookupException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _lookingUpCep = false);
    }
  }

  void _addAsset() {
    if (!_formKey.currentState!.validate()) return;
    String? optional(TextEditingController controller) {
      final value = controller.text.trim();
      return value.isEmpty ? null : value;
    }

    final address = OnboardingAddressDraft(
      cep: optional(_cep),
      street: optional(_street),
      number: optional(_number),
      complement: optional(_complement),
      neighborhood: optional(_neighborhood),
      city: optional(_city),
      state: optional(_state)?.toUpperCase(),
    );
    widget.onAssetAdded(
      OnboardingAssetDraft(
        type: _type,
        description: _description.text.trim(),
        value: parseMoney(_value.text),
        address: address.isEmpty ? null : address,
      ),
    );
    _formKey.currentState!.reset();
    for (final controller in [
      _description,
      _value,
      _cep,
      _street,
      _number,
      _complement,
      _neighborhood,
      _city,
      _state,
    ]) {
      controller.clear();
    }
    setState(() => _type = 'imovel');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Registre os bens conhecidos agora. Outros itens poderão ser incluídos depois.',
      ),
      const SizedBox(height: AppSpacing.lg),
      Form(
        key: _formKey,
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                key: ValueKey(_type),
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Categoria*'),
                items: assetTypes.entries
                    .where((entry) => entry.key != 'divida_financiamento')
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _type = value!),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [LengthLimitingTextInputFormatter(160)],
                decoration: const InputDecoration(
                  labelText: 'Descrição do bem*',
                ),
                validator: AppValidators.requiredText,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _value,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [AppInputFormatters.currency],
                decoration: const InputDecoration(
                  labelText: 'Valor estimado*',
                  prefixText: r'R$ ',
                ),
                validator: AppValidators.positiveMoney,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Endereço (opcional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cepField = TextFormField(
                    controller: _cep,
                    keyboardType: TextInputType.number,
                    inputFormatters: [AppInputFormatters.cep],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'CEP',
                      hintText: '00000-000',
                    ),
                    validator: AppValidators.optionalCep,
                  );
                  final lookup = OutlinedButton.icon(
                    onPressed:
                        InputSanitizers.digits(_cep.text).length == 8 &&
                            !_lookingUpCep
                        ? _lookupCep
                        : null,
                    icon: _lookingUpCep
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(LucideIcons.search),
                    label: Text(_lookingUpCep ? 'Buscando...' : 'Buscar CEP'),
                  );
                  if (constraints.maxWidth >= 520) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cepField),
                        const SizedBox(width: AppSpacing.sm),
                        lookup,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      cepField,
                      const SizedBox(height: AppSpacing.sm),
                      lookup,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              ResponsiveGrid(
                minItemWidth: 200,
                maxColumns: 2,
                spacing: AppSpacing.sm,
                children: [
                  TextFormField(
                    controller: _street,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Logradouro'),
                  ),
                  TextFormField(
                    controller: _number,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Número'),
                  ),
                  TextFormField(
                    controller: _complement,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Complemento'),
                  ),
                  TextFormField(
                    controller: _neighborhood,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Bairro'),
                  ),
                  TextFormField(
                    controller: _city,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Cidade'),
                  ),
                  TextFormField(
                    controller: _state,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [LengthLimitingTextInputFormatter(2)],
                    decoration: const InputDecoration(labelText: 'UF'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: _addAsset,
                icon: const Icon(LucideIcons.plus),
                label: const Text('Adicionar bem'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      Text(
        'Bens adicionados (${widget.assets.length})',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: AppSpacing.sm),
      if (widget.assets.isEmpty)
        const Text('Adicione ao menos um bem para concluir o cadastro.'),
      for (final (index, item) in widget.assets.indexed) ...[
        Card(
          child: ListTile(
            leading: const Icon(LucideIcons.landmark),
            title: Text(item.description),
            subtitle: Text(
              '${assetTypes[item.type] ?? item.type} • ${formatMoney(item.value)}',
            ),
            trailing: IconButton(
              tooltip: 'Remover bem',
              onPressed: () => widget.onAssetRemoved(index),
              icon: const Icon(LucideIcons.trash2),
            ),
          ),
        ),
        if (index < widget.assets.length - 1)
          const SizedBox(height: AppSpacing.xs),
      ],
    ],
  );
}
