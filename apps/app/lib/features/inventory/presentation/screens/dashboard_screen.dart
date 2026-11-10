import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/assets_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/widgets/dashboard_charts.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({
    super.key,
    required this.repository,
    required this.inventarioId,
    this.auditData,
  });
  final InventarioRepository? repository;
  final String inventarioId;
  final PainelAuditoria? auditData;

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  Future<DashboardInventario>? _future;

  @override
  void initState() {
    super.initState();
    if (widget.auditData == null) {
      _future = widget.repository!.obterDashboard(widget.inventarioId);
      widget.repository!.dataRevision.addListener(_refresh);
    }
  }

  void _refresh() {
    if (!mounted || widget.auditData != null) return;
    setState(() {
      _future = widget.repository!.obterDashboard(widget.inventarioId);
    });
  }

  @override
  void dispose() {
    if (widget.auditData == null) {
      widget.repository!.dataRevision.removeListener(_refresh);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.auditData != null) {
      return _DashboardContent(
        resumo: widget.auditData!.resumo,
        bens: widget.auditData!.bens,
        transactions: widget.auditData!.transacoes,
        inventarioId: widget.inventarioId,
        readOnly: true,
      );
    }
    return FutureBuilder<DashboardInventario>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return ErrorState(error: snapshot.error!);
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return _DashboardContent(
          resumo: snapshot.data!.resumo,
          bens: snapshot.data!.bens,
          transactions: snapshot.data!.transacoes,
          inventarioId: widget.inventarioId,
          readOnly: false,
        );
      },
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.resumo,
    required this.bens,
    required this.transactions,
    required this.inventarioId,
    required this.readOnly,
  });

  final ResumoInventario resumo;
  final List<Bem> bens;
  final List<Transacao> transactions;
  final String inventarioId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final monthBalance = resumo.entradasMesAtual - resumo.saidasMesAtual;
    return ScreenBody(
      children: [
        PageHeader(
          title: 'Espólio de ${resumo.nomeFalecido}',
          subtitle: 'Acompanhe os bens, as dívidas e as movimentações deste inventário.',
          actions: [
            if (!readOnly)
              OutlinedButton.icon(
                onPressed: () => context.go('/inventario/$inventarioId/bens'),
                icon: const Icon(LucideIcons.landmark),
                label: const Text('Gerenciar bens'),
              ),
          ],
        ),
        ResponsiveGrid(
          minItemWidth: 210,
          maxColumns: 4,
          spacing: AppSpacing.sm,
          children: [
            _KpiCard(
              icon: LucideIcons.wallet,
              label: 'Patrimônio líquido',
              value: resumo.patrimonioLiquido,
              color: AppColors.neutral,
              supportingText: 'Ativos menos obrigações',
            ),
            _KpiCard(
              icon: LucideIcons.trendingUp,
              label: 'Total de ativos',
              value: resumo.totalBens,
              color: AppColors.secondary,
              supportingText:
                  '${bens.where((item) => item.natureza == 'ativo').length} itens',
            ),
            _KpiCard(
              icon: LucideIcons.trendingDown,
              label: 'Total de dívidas',
              value: -resumo.totalDividas,
              color: AppColors.danger,
              supportingText:
                  '${bens.where((item) => item.natureza == 'passivo').length} obrigações',
            ),
            _KpiCard(
              icon: LucideIcons.landmark,
              label: 'Saldo em caixa',
              value: resumo.saldoCaixaTotal,
              color: AppColors.tertiary,
              supportingText:
                  'Mês: ${monthBalance >= 0 ? '+' : ''}${formatMoney(monthBalance)}',
            ),
          ],
        ),
        ResponsiveGrid(
          minItemWidth: 420,
          maxColumns: 2,
          children: [
            RepaintBoundary(child: AssetDistributionChart(items: bens)),
            RepaintBoundary(child: CashFlowChart(transactions: transactions)),
          ],
        ),
        Text(
          'Patrimônio em destaque',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (bens.isEmpty)
          const EmptyState(
            title: 'Acervo vazio',
            message: 'Nenhum bem foi registrado.',
          ),
        if (bens.isNotEmpty)
          ResponsiveGrid(
            minItemWidth: 300,
            maxColumns: 3,
            children: [for (final bem in bens.take(6)) AssetTile(bem: bem)],
          ),
        _RecentTransactions(items: transactions),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.supportingText,
  });

  final IconData icon;
  final String label;
  final double value;
  final Color color;
  final String supportingText;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatMoney(value),
            style: moneyStyle(context, size: 22, color: color),
          ),
        ),
        const SizedBox(height: 4),
        Text(supportingText, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
  );
}

class _RecentTransactions extends StatelessWidget {
  const _RecentTransactions({required this.items});

  final List<Transacao> items;

  @override
  Widget build(BuildContext context) {
    final recent = items.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Movimentações recentes',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (recent.isEmpty)
          const EmptyState(
            title: 'Nenhuma movimentação',
            message: 'Receitas e despesas aparecerão aqui.',
          ),
        for (final item in recent) ...[
          AppCard(
            child: Row(
              children: [
                Icon(
                  item.tipo == 'receita'
                      ? LucideIcons.arrowDownLeft
                      : LucideIcons.arrowUpRight,
                  color: item.tipo == 'receita'
                      ? AppColors.secondary
                      : AppColors.danger,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.titulo,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(formatDate(item.dataTransacao)),
                    ],
                  ),
                ),
                Text(
                  formatMoney(
                    item.tipo == 'receita' ? item.valor : -item.valor,
                  ),
                  style: moneyStyle(
                    context,
                    size: 15,
                    color: item.tipo == 'receita'
                        ? AppColors.secondary
                        : AppColors.danger,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
