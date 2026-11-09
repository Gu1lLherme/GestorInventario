import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/utils/formatters.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/forms/forms.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AssetsView extends StatefulWidget {
  const AssetsView({
    super.key,
    required this.repository,
    required this.inventarioId,
    this.readOnlyItems,
    this.readOnlyTransactions,
  });
  final InventarioRepository? repository;
  final String inventarioId;
  final List<Bem>? readOnlyItems;
  final List<Transacao>? readOnlyTransactions;

  @override
  State<AssetsView> createState() => _AssetsViewState();
}

class _AssetsViewState extends State<AssetsView> {
  late Future<List<Bem>> _future;
  String _filter = 'todos';
  bool get readOnly => widget.readOnlyItems != null;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _future = readOnly
      ? Future.value(widget.readOnlyItems)
      : widget.repository!.listarBens(widget.inventarioId);

  Future<void> _form([Bem? bem]) async {
    final changed = await showAssetForm(
      context,
      repository: widget.repository!,
      inventarioId: widget.inventarioId,
      bem: bem,
    );
    if (changed == true) setState(_reload);
  }

  Future<void> _showReadOnlyDetail(Bem bem) async {
    final transactions =
        widget.readOnlyTransactions
            ?.where((item) => item.bemId == bem.id)
            .toList() ??
        const <Transacao>[];
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            height: 130,
            decoration: BoxDecoration(
              color: AppColors.neutral,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Icon(
                bem.tipo == 'veiculo'
                    ? LucideIcons.car
                    : bem.tipo == 'imovel'
                    ? LucideIcons.home
                    : LucideIcons.landmark,
                size: 48,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(bem.descricao, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(formatMoney(bem.valor), style: moneyStyle(context, size: 26)),
          const SizedBox(height: 22),
          Text('Extrato', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (transactions.isEmpty)
            const EmptyState(
              title: 'Nenhum lançamento',
              message: 'Este bem ainda não possui movimentações.',
            ),
          for (final item in transactions)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.titulo),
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
                        size: 14,
                        color: item.tipo == 'receita'
                            ? AppColors.secondary
                            : AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Bem>>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.hasError) return ErrorState(error: snapshot.error!);
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final all = snapshot.data!;
      final items = _filter == 'todos'
          ? all
          : all.where((item) => item.natureza == _filter).toList();
      final net = all.fold<double>(
        0,
        (sum, item) =>
            sum + (item.natureza == 'ativo' ? item.valor : -item.valor),
      );
      return ScreenBody(
        children: [
          PageHeader(
            title: 'Bens e obrigações',
            subtitle:
                'Consulte, filtre e atualize os itens que compõem o espólio.',
            actions: [
              if (!readOnly)
                OutlinedButton.icon(
                  onPressed: () => context.go('/meus-inventarios'),
                  icon: const Icon(LucideIcons.chevronLeft),
                  label: const Text('Meus inventários'),
                ),
            ],
          ),
          _assetsHeader(context, net),
          if (items.isEmpty)
            const EmptyState(
              title: 'Nenhum item',
              message: 'Não há itens para este filtro.',
            ),
          if (items.isNotEmpty)
            ResponsiveGrid(
              minItemWidth: 300,
              maxColumns: 3,
              children: [
                for (final bem in items)
                  AssetTile(
                    bem: bem,
                    onTap: readOnly
                        ? () => _showReadOnlyDetail(bem)
                        : () => context.push(
                            '/inventario/${widget.inventarioId}/bens/${bem.id}',
                          ),
                    trailing: readOnly
                        ? null
                        : PopupMenuButton<String>(
                            onSelected: (action) async {
                              if (action == 'edit') return _form(bem);
                              if (await confirmDelete(context, bem.descricao)) {
                                await widget.repository!.excluirBem(bem.id);
                                setState(_reload);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Editar'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Excluir'),
                              ),
                            ],
                          ),
                  ),
              ],
            ),
        ],
      );
    },
  );

  Widget _assetsHeader(BuildContext context, double net) {
    final summary = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Patrimônio líquido apurado'),
          const SizedBox(height: 6),
          Text(formatMoney(net), style: moneyStyle(context)),
        ],
      ),
    );
    final filters = SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'todos', label: Text('Todos')),
        ButtonSegment(value: 'ativo', label: Text('Bens')),
        ButtonSegment(value: 'passivo', label: Text('Dívidas')),
      ],
      selected: {_filter},
      onSelectionChanged: (value) => setState(() => _filter = value.first),
    );
    final add = ElevatedButton.icon(
      onPressed: () => _form(),
      icon: const Icon(LucideIcons.plus),
      label: const Text('Novo item'),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 820) {
          return Row(
            children: [
              Expanded(child: summary),
              const SizedBox(width: AppSpacing.lg),
              SizedBox(width: 340, child: filters),
              if (!readOnly) ...[
                const SizedBox(width: AppSpacing.sm),
                SizedBox(width: 170, child: add),
              ],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            summary,
            const SizedBox(height: AppSpacing.lg),
            filters,
            if (!readOnly) ...[const SizedBox(height: AppSpacing.sm), add],
          ],
        );
      },
    );
  }
}

class AssetTile extends StatelessWidget {
  const AssetTile({super.key, required this.bem, this.onTap, this.trailing});
  final Bem bem;
  final VoidCallback? onTap;
  final Widget? trailing;

  IconData get icon => switch (bem.tipo) {
    'imovel' => LucideIcons.home,
    'veiculo' => LucideIcons.car,
    'conta_bancaria' || 'investimento' || 'empresa' => LucideIcons.landmark,
    _ => LucideIcons.fileWarning,
  };

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.neutral,
          child: Icon(icon),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bem.descricao,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(assetTypes[bem.tipo] ?? 'Outros'),
                  if (bem.natureza == 'passivo')
                    const StatusBadge(
                      label: 'Obrigação',
                      status: AppStatus.danger,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                formatMoney(bem.natureza == 'passivo' ? -bem.valor : bem.valor),
                style: moneyStyle(
                  context,
                  size: 16,
                  color: bem.natureza == 'passivo'
                      ? AppColors.danger
                      : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
