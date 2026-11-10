import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/widgets/plan_access_widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({super.key, required this.repository});

  final InventarioRepository repository;

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  late Future<(List<Inventario>, bool)> _future;
  bool _redirectScheduled = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _redirectScheduled = false;
    _future = Future.wait<dynamic>([
      widget.repository.listarInventarios(),
      widget.repository.temPlanoPremium(),
    ]).then((values) => (values[0] as List<Inventario>, values[1] as bool));
  }

  void _redirectEmptyInventory() {
    if (_redirectScheduled) return;
    _redirectScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go('/onboarding');
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: FutureBuilder<(List<Inventario>, bool)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorState(
              error: snapshot.error!,
              onRetry: () => setState(_load),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!.$1;
          final premium = snapshot.data!.$2;
          if (items.isEmpty) {
            _redirectEmptyInventory();
            return Center(
              child: Semantics(
                label: 'Preparando cadastro do primeiro inventário',
                child: const CircularProgressIndicator(),
              ),
            );
          }
          return ScreenBody(
            children: [
              PageHeader(
                title: 'Inventários',
                subtitle: 'Escolha um inventário para continuar ou comece um novo cadastro.',
                actions: [
                  ElevatedButton.icon(
                    onPressed: premium
                        ? () => context.go('/onboarding')
                        : () => showUpgradePrompt(
                            context,
                            repository: widget.repository,
                            feature: 'segundo_inventario',
                            title:
                                'Organize mais de um inventário na mesma conta',
                            message: 'No plano gratuito, você pode manter um inventário. Registre seu interesse para acompanhar outros espólios.',
                          ),
                    icon: const Icon(LucideIcons.plus),
                    label: const Text('Novo inventário'),
                  ),
                ],
              ),
              ResponsiveGrid(
                minItemWidth: 300,
                maxColumns: 3,
                children: [
                  for (final item in items)
                    InventorySummaryCard(
                      item: item,
                      onOpen: () => context.go('/inventario/${item.id}/home'),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}

class InventorySummaryCard extends StatelessWidget {
  const InventorySummaryCard({
    super.key,
    required this.item,
    required this.onOpen,
  });

  final Inventario item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 232,
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLow,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.landmark,
                  color: AppColors.neutral,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Espólio de ${item.nomeFalecido}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusBadge(
              label: item.onboardingConcluido
                  ? 'Cadastro concluído'
                  : 'Cadastro em andamento',
              status: item.onboardingConcluido
                  ? AppStatus.success
                  : AppStatus.pending,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onOpen,
              icon: const Icon(LucideIcons.arrowRight),
              label: const Text('Acessar gestão'),
            ),
          ),
        ],
      ),
    ),
  );
}
