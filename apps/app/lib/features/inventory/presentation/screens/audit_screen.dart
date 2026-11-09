import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_shell.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/assets_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/dashboard_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/family_screen.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AuditScreen extends StatefulWidget {
  const AuditScreen({super.key, required this.repository, required this.token});
  final InventarioRepository repository;
  final String token;
  @override
  State<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends State<AuditScreen> {
  late final Future<PainelAuditoria> _future = widget.repository
      .obterPainelHerdeiro(widget.token);
  int _index = 0;
  @override
  Widget build(BuildContext context) => AdaptiveInventoryShell(
    title: ['Resumo do espólio', 'Bens e extratos', 'Família'][_index],
    selectedIndex: _index,
    destinations: const [
      AdaptiveDestination(icon: LucideIcons.layoutDashboard, label: 'Resumo'),
      AdaptiveDestination(icon: LucideIcons.landmark, label: 'Bens e extratos'),
      AdaptiveDestination(icon: LucideIcons.users, label: 'Família'),
    ],
    onDestinationSelected: (value) => setState(() => _index = value),
    topBanner: const AuditBanner(),
    body: FutureBuilder<PainelAuditoria>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return ErrorState(error: snapshot.error!);
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data!;
        return switch (_index) {
          0 => DashboardView(
            repository: null,
            inventarioId: data.resumo.inventarioId,
            auditData: data,
          ),
          1 => AssetsView(
            repository: null,
            inventarioId: data.resumo.inventarioId,
            readOnlyItems: data.bens,
            readOnlyTransactions: data.transacoes,
          ),
          _ => FamilyView(
            repository: null,
            inventarioId: data.resumo.inventarioId,
            readOnlyItems: data.herdeiros,
          ),
        };
      },
    ),
  );
}
