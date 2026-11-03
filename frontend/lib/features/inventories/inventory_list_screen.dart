import 'package:flutter/material.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/widgets/adaptive_layout.dart';
import 'package:frontend/core/widgets/app_widgets.dart';
import 'package:frontend/models/models.dart';
import 'package:frontend/repositories/inventario_repository.dart';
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
    appBar: AppBar(
      title: const Text('Seus Inventários'),
      flexibleSpace: const GlassSurface(child: SizedBox.expand()),
      actions: [
        IconButton(
          tooltip: 'Sair',
          onPressed: () async {
            await widget.repository.signOut();
            if (context.mounted) context.go('/login');
          },
          icon: const Icon(LucideIcons.logOut),
        ),
      ],
    ),
    body: FutureBuilder<List<Inventario>>(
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
            const Text(
              'Selecione um espólio para administrar ou inicie um novo.',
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
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            LucideIcons.landmark,
                            color: AppColors.neutral,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Espólio de ${item.nomeFalecido}',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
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
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () =>
                                context.go('/inventario/${item.id}/home'),
                            icon: const Icon(LucideIcons.arrowRight),
                            label: const Text('Acessar gestão'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            OutlinedButton.icon(
              onPressed: () => context.go('/onboarding'),
              icon: const Icon(LucideIcons.plus),
              label: const Text('Iniciar novo inventário'),
            ),
          ],
        );
      },
    ),
  );
}
