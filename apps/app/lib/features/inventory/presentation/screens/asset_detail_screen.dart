import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/forms/forms.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/widgets/plan_access_widgets.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AssetDetailScreen extends StatefulWidget {
  const AssetDetailScreen({
    super.key,
    required this.repository,
    required this.inventarioId,
    required this.bemId,
  });
  final InventarioRepository repository;
  final String inventarioId;
  final String bemId;
  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  late Future<DashboardInventario> _future;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() =>
      _future = widget.repository.obterDashboard(widget.inventarioId);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: FutureBuilder<DashboardInventario>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) return ErrorState(error: snapshot.error!);
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          final bem = data.bens.firstWhere((item) => item.id == widget.bemId);
          final transactions = data.transacoes
              .where((item) => item.bemId == widget.bemId)
              .toList();
          return ScreenBody(
            children: [
              PageHeader(
                title: 'Detalhes do bem',
                subtitle: bem.descricao,
                actions: [
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.go('/inventario/${widget.inventarioId}/bens'),
                    icon: const Icon(LucideIcons.arrowLeft),
                    label: const Text('Voltar aos bens'),
                  ),
                ],
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final overview = _detailOverview(
                    context,
                    bem,
                    data.bens,
                    data.acesso,
                  );
                  final ledger = _transactionLedger(
                    context,
                    transactions,
                    data.acesso,
                  );
                  if (constraints.maxWidth >= 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 360, child: overview),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: ledger),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      overview,
                      const SizedBox(height: AppSpacing.lg),
                      ledger,
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _detailOverview(
    BuildContext context,
    Bem bem,
    List<Bem> assets,
    AcessoPlano access,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        height: 180,
        decoration: BoxDecoration(
          color: AppColors.neutral,
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: AppShadows.card,
        ),
        child: Center(
          child: Icon(
            bem.tipo == 'veiculo'
                ? LucideIcons.car
                : bem.tipo == 'imovel'
                ? LucideIcons.home
                : LucideIcons.landmark,
            size: 58,
            color: Colors.white,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      Text(bem.descricao, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: AppSpacing.sm),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Valor estimado'),
            Text(formatMoney(bem.valor), style: moneyStyle(context, size: 28)),
            if (bem.identificacao != null) Text(bem.identificacao!),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      ElevatedButton.icon(
        onPressed: () => _addTransaction(bem, assets, access),
        icon: const Icon(LucideIcons.plusCircle),
        label: const Text('Novo lançamento contábil'),
      ),
    ],
  );

  Widget _transactionLedger(
    BuildContext context,
    List<Transacao> transactions,
    AcessoPlano access,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Histórico de lançamentos',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: AppSpacing.sm),
      if (access.premium || access.bemContabilFreemiumId == widget.bemId) ...[
        TransactionQuota(access: access),
        const SizedBox(height: AppSpacing.md),
      ] else ...[
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Acompanhe a contabilidade dos demais bens',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'No plano gratuito, você escolhe um bem para registrar até cinco entradas e cinco saídas.',
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => showUpgradePrompt(
                  context,
                  repository: widget.repository,
                  feature: 'contabilidade_outro_bem',
                  title: 'Acompanhe a contabilidade dos demais bens',
                  message: 'No plano completo, cada bem pode ter seu próprio histórico de entradas e saídas.',
                ),
                child: const Text('Tenho interesse'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      if (transactions.isEmpty)
        const EmptyState(
          title: 'Nenhum lançamento',
          message: 'Cadastre receitas e despesas vinculadas a este bem.',
        ),
      for (final item in transactions) ...[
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
              const SizedBox(width: 12),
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
                formatMoney(item.tipo == 'receita' ? item.valor : -item.valor),
                style: moneyStyle(
                  context,
                  size: 15,
                  color: item.tipo == 'receita'
                      ? AppColors.secondary
                      : AppColors.danger,
                ),
              ),
              IconButton(
                onPressed: () async {
                  if (await confirmDelete(context, item.titulo)) {
                    await widget.repository.excluirTransacao(item.id);
                    setState(_reload);
                  }
                },
                icon: const Icon(
                  LucideIcons.trash2,
                  size: 18,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    ],
  );

  Future<void> _addTransaction(
    Bem bem,
    List<Bem> assets,
    AcessoPlano access,
  ) async {
    var currentAccess = access;
    final selectionCanChange =
        !access.premium &&
        (access.bemContabilFreemiumId == null ||
            (access.entradasUsadas == 0 && access.saidasUsadas == 0));
    if (selectionCanChange && access.bemContabilFreemiumId != bem.id) {
      final selected = await showManagedAssetSelector(
        context,
        repository: widget.repository,
        inventarioId: widget.inventarioId,
        assets: assets,
      );
      if (selected == null || !mounted) return;
      final refreshed = await widget.repository.obterDashboard(
        widget.inventarioId,
      );
      if (!mounted) return;
      currentAccess = refreshed.acesso;
      setState(() => _future = Future.value(refreshed));
    }

    if (!currentAccess.premium &&
        currentAccess.bemContabilFreemiumId != bem.id) {
      await showUpgradePrompt(
        context,
        repository: widget.repository,
        feature: 'contabilidade_outro_bem',
        title: 'Acompanhe a contabilidade dos demais bens',
        message: 'No plano completo, cada bem pode ter seu próprio histórico de entradas e saídas.',
      );
      return;
    }

    if (!currentAccess.podeAdicionarEntrada &&
        !currentAccess.podeAdicionarSaida) {
      await showUpgradePrompt(
        context,
        repository: widget.repository,
        feature: 'mais_transacoes',
        title: 'Continue os lançamentos deste bem',
        message: 'Você chegou a 5 entradas e 5 saídas no plano gratuito.',
      );
      return;
    }

    final changed = await showTransactionForm(
      context,
      repository: widget.repository,
      inventarioId: widget.inventarioId,
      bemId: widget.bemId,
      access: currentAccess,
    );
    if (changed == true && mounted) setState(_reload);
  }
}
