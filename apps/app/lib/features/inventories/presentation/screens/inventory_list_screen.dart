import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({super.key, required this.repository});
  final InventarioRepository repository;

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  late Future<List<Inventario>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _future = widget.repository.listarInventarios();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: FutureBuilder<List<Inventario>>(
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
          final items = snapshot.data!;
          return ScreenBody(
            children: [
              PageHeader(
                title: 'Seus inventários',
                subtitle:
                    'Selecione um espólio para administrar ou inicie um novo.',
                actions: [
                  ElevatedButton.icon(
                    onPressed: () => context.go('/onboarding'),
                    icon: const Icon(LucideIcons.plus),
                    label: const Text('Novo inventário'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await widget.repository.signOut();
                      if (context.mounted) context.go('/login');
                    },
                    icon: const Icon(LucideIcons.logOut),
                    label: const Text('Sair'),
                  ),
                ],
              ),
              if (items.isEmpty)
                const EmptyState(
                  title: 'Nenhum inventário',
                  message: 'Cadastre o autor da herança e os primeiros dados do espólio.',
                ),
              if (items.isNotEmpty)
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
