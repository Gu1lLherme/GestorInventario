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
        subtitle: 'Dados da conta, plano e opções do inventário.',
        actions: [
          OutlinedButton.icon(
            onPressed: () => context.go('/inventarios'),
            icon: const Icon(LucideIcons.chevronLeft),
            label: const Text('Trocar de inventário'),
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
          FutureBuilder<bool>(
            future: repository.temPlanoPremium(),
            builder: (context, snapshot) => AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    snapshot.data == true
                        ? LucideIcons.sparkles
                        : LucideIcons.user,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.data == true ? 'Plano completo' : 'Plano gratuito',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    snapshot.data == true
                        ? 'Gerencie inventários, lançamentos e compartilhamentos sem os limites do plano gratuito.'
                        : 'Gerencie um inventário e acompanhe até 5 entradas e 5 saídas de um bem.',
                  ),
                ],
              ),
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
