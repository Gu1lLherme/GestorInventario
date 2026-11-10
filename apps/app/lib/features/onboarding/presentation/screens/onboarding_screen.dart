import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/widgets/plan_access_widgets.dart';
import 'package:gestor_inventario_app/features/onboarding/domain/onboarding_drafts.dart';
import 'package:gestor_inventario_app/features/onboarding/presentation/widgets/onboarding_steps.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

const _regimes = <String, ({String title, String description})>{
  'comunhao_parcial': (
    title: 'Comunhão parcial',
    description: 'Em geral, considera os bens adquiridos durante a relação.',
  ),
  'comunhao_universal': (
    title: 'Comunhão universal',
    description:
        'Em geral, reúne os bens anteriores e os adquiridos durante a relação.',
  ),
  'separacao_total': (
    title: 'Separação total',
    description: 'Cada pessoa mantém seu próprio patrimônio.',
  ),
  'separacao_obrigatoria': (
    title: 'Separação obrigatória',
    description: 'Separação de bens determinada pela legislação em situações específicas.',
  ),
  'uniao_estavel': (
    title: 'União estável',
    description: 'Use quando a relação era uma união estável; confira o regime no documento existente.',
  ),
};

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
  late final Future<bool> _canCreate;

  @override
  void initState() {
    super.initState();
    _canCreate = _canCreateInventory();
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

  Future<bool> _canCreateInventory() async {
    final values = await Future.wait<dynamic>([
      widget.repository.listarInventarios(),
      widget.repository.temPlanoPremium(),
    ]);
    return (values[1] as bool) || (values[0] as List).isEmpty;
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
      child: FutureBuilder<bool>(
        future: _canCreate,
        builder: (context, accessSnapshot) {
          if (accessSnapshot.hasError) {
            return ErrorState(error: accessSnapshot.error!);
          }
          if (!accessSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!accessSnapshot.data!) return _inventoryLimit(context);
          return LayoutBuilder(
            builder: (context, constraints) {
              final expanded = AppBreakpoints.isExpanded(constraints.maxWidth);
              final content = Column(
                children: [
                  if (!expanded)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: LinearProgressIndicator(
                        value: (_step + 1) / 3,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(99),
                        backgroundColor: AppColors.primary,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.secondary,
                        ),
                      ),
                    ),
                  Expanded(
                    child: ScreenBody(
                      maxWidth: 820,
                      children: [
                        const PageHeader(
                          title: 'Comece pelo essencial',
                          subtitle: 'Vamos registrar os dados básicos para criar o inventário no sistema.',
                        ),
                        Text(
                          'Etapa ${_step + 1} de 3',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        Text(
                          [
                            'Dados do falecido',
                            'Inventariante e família',
                            'Bens do espólio',
                          ][_step],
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
          );
        },
      ),
    ),
  );

  Widget _inventoryLimit(BuildContext context) => ScreenBody(
    maxWidth: 640,
    children: [
      const PageHeader(
        title: 'Organize mais de um inventário na mesma conta',
        subtitle: 'No plano gratuito, você pode manter um inventário por vez.',
      ),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(LucideIcons.sparkles, color: AppColors.secondary),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Registre seu interesse para acompanhar outros espólios no plano completo.',
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => showUpgradePrompt(
                context,
                repository: widget.repository,
                feature: 'segundo_inventario',
                title: 'Organize mais de um inventário na mesma conta',
                message: 'No plano gratuito, você pode manter um inventário. Registre seu interesse para acompanhar outros espólios.',
              ),
              child: const Text('Tenho interesse'),
            ),
            TextButton(
              onPressed: () => context.go('/inventarios'),
              child: const Text('Voltar aos inventários'),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _currentStep() => switch (_step) {
    0 => Form(
      key: _estateFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tenha a certidão de óbito por perto para conferir as informações.',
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
          _RegimeSelector(
            value: _regime,
            onChanged: (value) => setState(() => _regime = value),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Confira a certidão, escritura ou pacto existente. Em caso de dúvida, consulte o profissional responsável pelo inventário.',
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
            'Registre as informações que você já tem. Outros dados podem ser incluídos depois.',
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
                    [
                      'Dados do falecido',
                      'Inventariante e família',
                      'Bens do espólio',
                    ][index],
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

class _RegimeSelector extends StatelessWidget {
  const _RegimeSelector({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = _regimes[value]!;
    return Semantics(
      button: true,
      label: 'Regime de bens: ${selected.title}',
      child: AppCard(
        onTap: () async {
          final result = await showAdaptiveModal<String>(
            context: context,
            builder: (modalContext) => ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(
                  'Regime de bens',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Selecione a opção indicada nos documentos da relação.',
                ),
                const SizedBox(height: AppSpacing.md),
                for (final entry in _regimes.entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      entry.key == value
                          ? LucideIcons.checkCircle2
                          : LucideIcons.circle,
                      color: entry.key == value
                          ? AppColors.secondary
                          : AppColors.muted,
                    ),
                    title: Text(entry.value.title),
                    subtitle: Text(entry.value.description),
                    onTap: () => Navigator.pop(modalContext, entry.key),
                  ),
              ],
            ),
          );
          if (result != null) onChanged(result);
        },
        child: Row(
          children: [
            const Icon(LucideIcons.scale),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(selected.description),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronDown),
          ],
        ),
      ),
    );
  }
}
