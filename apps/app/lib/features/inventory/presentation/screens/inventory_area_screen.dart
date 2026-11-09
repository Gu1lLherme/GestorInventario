import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_shell.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/assets_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/dashboard_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/family_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/settings_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class InventoryAreaScreen extends StatelessWidget {
  const InventoryAreaScreen({
    super.key,
    required this.repository,
    required this.inventarioId,
    required this.section,
  });
  final InventarioRepository repository;
  final String inventarioId;
  final String section;

  int get index => switch (section) {
    'bens' => 1,
    'familia' => 2,
    'config' => 3,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) => AdaptiveInventoryShell(
    title: ['Início', 'Bens e Obrigações', 'Família', 'Configurações'][index],
    selectedIndex: index,
    destinations: const [
      AdaptiveDestination(icon: LucideIcons.layoutDashboard, label: 'Início'),
      AdaptiveDestination(icon: LucideIcons.landmark, label: 'Bens'),
      AdaptiveDestination(icon: LucideIcons.users, label: 'Família'),
      AdaptiveDestination(icon: LucideIcons.settings, label: 'Ajustes'),
    ],
    onAccountPressed: () => context.go('/meus-inventarios'),
    onDestinationSelected: (value) {
      final target = ['home', 'bens', 'familia', 'config'][value];
      context.go('/inventario/$inventarioId/$target');
    },
    body: switch (index) {
      0 => DashboardView(repository: repository, inventarioId: inventarioId),
      1 => AssetsView(repository: repository, inventarioId: inventarioId),
      2 => FamilyView(repository: repository, inventarioId: inventarioId),
      _ => SettingsView(repository: repository, inventarioId: inventarioId),
    },
  );
}
