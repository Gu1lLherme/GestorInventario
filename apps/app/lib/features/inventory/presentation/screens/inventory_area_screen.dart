import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_shell.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/assets_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/dashboard_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/family_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/settings_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class InventoryAreaScreen extends StatefulWidget {
  const InventoryAreaScreen({
    super.key,
    required this.repository,
    required this.inventarioId,
    required this.section,
  });
  final InventarioRepository repository;
  final String inventarioId;
  final String section;

  @override
  State<InventoryAreaScreen> createState() => _InventoryAreaScreenState();
}

class _InventoryAreaScreenState extends State<InventoryAreaScreen> {
  final List<Widget?> _pages = List<Widget?>.filled(4, null);

  int get index => switch (widget.section) {
    'bens' => 1,
    'familia' => 2,
    'config' => 3,
    _ => 0,
  };

  @override
  void initState() {
    super.initState();
    _ensurePage(index);
  }

  @override
  void didUpdateWidget(covariant InventoryAreaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ensurePage(index);
  }

  void _ensurePage(int pageIndex) {
    _pages[pageIndex] ??= switch (pageIndex) {
      0 => DashboardView(
        repository: widget.repository,
        inventarioId: widget.inventarioId,
      ),
      1 => AssetsView(
        repository: widget.repository,
        inventarioId: widget.inventarioId,
      ),
      2 => FamilyView(
        repository: widget.repository,
        inventarioId: widget.inventarioId,
      ),
      _ => SettingsView(
        repository: widget.repository,
        inventarioId: widget.inventarioId,
      ),
    };
  }

  Widget _preservedPages() => Stack(
    children: [
      for (var pageIndex = 0; pageIndex < _pages.length; pageIndex++)
        if (_pages[pageIndex] != null)
          Positioned.fill(
            child: Offstage(
              offstage: pageIndex != index,
              child: TickerMode(
                enabled: pageIndex == index,
                child: _pages[pageIndex]!,
              ),
            ),
          ),
    ],
  );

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
    onDestinationSelected: (value) {
      final target = ['home', 'bens', 'familia', 'config'][value];
      context.go('/inventario/${widget.inventarioId}/$target');
    },
    body: _preservedPages(),
  );
}
