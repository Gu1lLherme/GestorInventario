import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.repository,
    required this.inventarioId,
  });
  final InventarioRepository repository;
  final String inventarioId;
  @override
  Widget build(BuildContext context) => ScreenBody(
    children: [
      PageHeader(
        title: 'Configurações',
        subtitle: 'Gestão da conta e do inventário.',
        actions: [
          OutlinedButton.icon(
            onPressed: () => context.go('/meus-inventarios'),
            icon: const Icon(LucideIcons.chevronLeft),
            label: const Text('Meus inventários'),
          ),
        ],
      ),
      ResponsiveGrid(
        minItemWidth: 320,
        maxColumns: 2,
        children: [
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(LucideIcons.user),
              title: Text(repository.currentUser?.email ?? 'Inventariante'),
              subtitle: const Text('Inventariante autenticado'),
            ),
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(LucideIcons.shieldCheck, color: AppColors.secondary),
                const SizedBox(height: 8),
                Text(
                  'V1 funcional',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Text(
                  'Todo o CRUD está disponível, sem bloqueio de paywall.',
                ),
              ],
            ),
          ),
        ],
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: OutlinedButton.icon(
            onPressed: () async {
              await repository.signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(LucideIcons.logOut),
            label: const Text('Sair da conta'),
          ),
        ),
      ),
    ],
  );
}
