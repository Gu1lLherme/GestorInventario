import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/utils/formatters.dart';
import 'package:frontend/core/widgets/app_widgets.dart';
import 'package:frontend/features/inventory/forms.dart';
import 'package:frontend/models/models.dart';
import 'package:frontend/repositories/inventario_repository.dart';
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        ['Início', 'Bens e Obrigações', 'Família', 'Configurações'][index],
      ),
      actions: [
        IconButton(
          onPressed: () => context.go('/meus-inventarios'),
          icon: const Icon(LucideIcons.user),
        ),
      ],
    ),
    body: switch (index) {
      0 => DashboardView(repository: repository, inventarioId: inventarioId),
      1 => AssetsView(repository: repository, inventarioId: inventarioId),
      2 => FamilyView(repository: repository, inventarioId: inventarioId),
      _ => SettingsView(repository: repository, inventarioId: inventarioId),
    },
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) {
        final target = ['home', 'bens', 'familia', 'config'][value];
        context.go('/inventario/$inventarioId/$target');
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(LucideIcons.layoutDashboard),
          label: 'Início',
        ),
        NavigationDestination(icon: Icon(LucideIcons.landmark), label: 'Bens'),
        NavigationDestination(icon: Icon(LucideIcons.users), label: 'Família'),
        NavigationDestination(
          icon: Icon(LucideIcons.settings),
          label: 'Ajustes',
        ),
      ],
    ),
  );
}

class DashboardView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    if (auditData != null) {
      return _DashboardContent(
        resumo: auditData!.resumo,
        bens: auditData!.bens,
      );
    }
    return FutureBuilder<(ResumoInventario, List<Bem>)>(
      future:
          Future.wait<dynamic>([
            repository!.obterResumo(inventarioId),
            repository!.listarBens(inventarioId),
          ]).then(
            (values) => (values[0] as ResumoInventario, values[1] as List<Bem>),
          ),
      builder: (context, snapshot) {
        if (snapshot.hasError) return ErrorState(error: snapshot.error!);
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return _DashboardContent(
          resumo: snapshot.data!.$1,
          bens: snapshot.data!.$2,
        );
      },
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.resumo, required this.bens});
  final ResumoInventario resumo;
  final List<Bem> bens;

  @override
  Widget build(BuildContext context) => ScreenBody(
    children: [
      Text(
        'Espólio de ${resumo.nomeFalecido}',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Patrimônio líquido estimado'),
            const SizedBox(height: 8),
            Text(
              formatMoney(resumo.patrimonioLiquido),
              style: moneyStyle(context, size: 30),
            ),
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Ativos',
                    value: resumo.totalBens,
                    color: AppColors.secondary,
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Dívidas',
                    value: -resumo.totalDividas,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      Row(
        children: [
          Expanded(
            child: AppCard(
              child: _Metric(
                label: 'Entradas no mês',
                value: resumo.entradasMesAtual,
                color: AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppCard(
              child: _Metric(
                label: 'Saídas no mês',
                value: -resumo.saidasMesAtual,
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
      Text(
        'Ativos sob custódia',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      if (bens.isEmpty)
        const EmptyState(
          title: 'Acervo vazio',
          message: 'Nenhum bem foi registrado.',
        ),
      for (final bem in bens.take(3)) AssetTile(bem: bem),
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 4),
      FittedBox(
        child: Text(
          formatMoney(value),
          style: moneyStyle(context, size: 16, color: color),
        ),
      ),
    ],
  );
}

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
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Patrimônio líquido apurado'),
                const SizedBox(height: 6),
                Text(formatMoney(net), style: moneyStyle(context)),
              ],
            ),
          ),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'todos', label: Text('Todos')),
              ButtonSegment(value: 'ativo', label: Text('Bens')),
              ButtonSegment(value: 'passivo', label: Text('Dívidas')),
            ],
            selected: {_filter},
            onSelectionChanged: (value) =>
                setState(() => _filter = value.first),
          ),
          if (items.isEmpty)
            const EmptyState(
              title: 'Nenhum item',
              message: 'Não há itens para este filtro.',
            ),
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
                        PopupMenuItem(value: 'edit', child: Text('Editar')),
                        PopupMenuItem(value: 'delete', child: Text('Excluir')),
                      ],
                    ),
            ),
          if (!readOnly)
            ElevatedButton.icon(
              onPressed: () => _form(),
              icon: const Icon(LucideIcons.plus),
              label: const Text('Novo item'),
            ),
        ],
      );
    },
  );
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
    child: InkWell(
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
                  formatMoney(
                    bem.natureza == 'passivo' ? -bem.valor : bem.valor,
                  ),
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
    ),
  );
}

class FamilyView extends StatefulWidget {
  const FamilyView({
    super.key,
    required this.repository,
    required this.inventarioId,
    this.readOnlyItems,
    this.auditToken,
  });
  final InventarioRepository? repository;
  final String inventarioId;
  final List<Herdeiro>? readOnlyItems;
  final String? auditToken;

  @override
  State<FamilyView> createState() => _FamilyViewState();
}

class _FamilyViewState extends State<FamilyView> {
  late Future<List<Herdeiro>> _future;
  Future<ResumoInventario>? _summaryFuture;
  bool get readOnly => widget.readOnlyItems != null;
  @override
  void initState() {
    super.initState();
    _reload();
    if (!readOnly && widget.auditToken == null) {
      _summaryFuture = widget.repository!.obterResumo(widget.inventarioId);
    }
  }

  void _reload() => _future = readOnly
      ? Future.value(widget.readOnlyItems)
      : widget.repository!.listarHerdeiros(widget.inventarioId);
  Future<void> _form([Herdeiro? item]) async {
    final changed = await showHeirForm(
      context,
      repository: widget.repository!,
      inventarioId: widget.inventarioId,
      herdeiro: item,
    );
    if (changed == true) setState(_reload);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Herdeiro>>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.hasError) return ErrorState(error: snapshot.error!);
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final items = snapshot.data!;
      return ScreenBody(
        children: [
          Text(
            'Família e participantes',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text('${items.length} integrantes • Gestão transparente de acessos'),
          if (!readOnly)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(LucideIcons.keyRound, color: AppColors.tertiary),
                  const SizedBox(height: 8),
                  Text(
                    'Link de auditoria familiar',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Text(
                    'Acesso seguro somente leitura para os herdeiros.',
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final token =
                          widget.auditToken ??
                          (await _summaryFuture!).tokenAuditoria;
                      if (token == null || token.isEmpty) {
                        if (context.mounted) {
                          showMessage(context, 'Token ainda não disponível.');
                        }
                        return;
                      }
                      final url = Uri.base
                          .resolve('/auditoria?token=$token')
                          .toString();
                      await Clipboard.setData(ClipboardData(text: url));
                      if (context.mounted) {
                        showMessage(context, 'Link copiado.');
                      }
                    },
                    icon: const Icon(LucideIcons.share2),
                    label: const Text('Gerar e copiar link'),
                  ),
                ],
              ),
            ),
          if (items.isEmpty)
            const EmptyState(
              title: 'Nenhum familiar',
              message: 'Adicione os participantes do espólio.',
            ),
          for (final item in items)
            AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    child: Text(
                      item.nome.isEmpty ? '?' : item.nome[0].toUpperCase(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.nome,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          item.email ??
                              kinshipTypes[item.parentesco] ??
                              'Familiar',
                        ),
                        Text(
                          item.papelEspolio.replaceAll('_', ' '),
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  if (!readOnly)
                    PopupMenuButton<String>(
                      onSelected: (action) async {
                        if (action == 'edit') return _form(item);
                        if (await confirmDelete(context, item.nome)) {
                          await widget.repository!.excluirHerdeiro(item.id);
                          setState(_reload);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Editar')),
                        PopupMenuItem(value: 'delete', child: Text('Excluir')),
                      ],
                    ),
                ],
              ),
            ),
          if (!readOnly)
            ElevatedButton.icon(
              onPressed: () => _form(),
              icon: const Icon(LucideIcons.plus),
              label: const Text('Adicionar familiar'),
            ),
        ],
      );
    },
  );
}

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
      Text('Configurações', style: Theme.of(context).textTheme.headlineSmall),
      const Text('Gestão da conta e do inventário'),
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
            const Text('Todo o CRUD está disponível, sem bloqueio de paywall.'),
          ],
        ),
      ),
      OutlinedButton.icon(
        onPressed: () async {
          await repository.signOut();
          if (context.mounted) context.go('/login');
        },
        icon: const Icon(LucideIcons.logOut),
        label: const Text('Sair da conta'),
      ),
    ],
  );
}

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
  late Future<(Bem, List<Transacao>)> _future;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _future = Future.wait<dynamic>([
    widget.repository.obterBem(widget.bemId),
    widget.repository.listarTransacoes(
      widget.inventarioId,
      bemId: widget.bemId,
    ),
  ]).then((values) => (values[0] as Bem, values[1] as List<Transacao>));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalhes do bem')),
    body: FutureBuilder<(Bem, List<Transacao>)>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) return ErrorState(error: snapshot.error!);
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final bem = snapshot.data!.$1;
        final transactions = snapshot.data!.$2;
        return ScreenBody(
          children: [
            Container(
              height: 150,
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
                  size: 54,
                  color: Colors.white,
                ),
              ),
            ),
            Text(
              bem.descricao,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Valor estimado'),
                  Text(
                    formatMoney(bem.valor),
                    style: moneyStyle(context, size: 28),
                  ),
                  if (bem.identificacao != null) Text(bem.identificacao!),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final changed = await showTransactionForm(
                  context,
                  repository: widget.repository,
                  inventarioId: widget.inventarioId,
                  bemId: widget.bemId,
                );
                if (changed == true) setState(_reload);
              },
              icon: const Icon(LucideIcons.plusCircle),
              label: const Text('Novo lançamento contábil'),
            ),
            Text(
              'Histórico de lançamentos',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (transactions.isEmpty)
              const EmptyState(
                title: 'Nenhum lançamento',
                message: 'Cadastre receitas e despesas vinculadas a este bem.',
              ),
            for (final item in transactions)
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
          ],
        );
      },
    ),
  );
}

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
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const AuditBanner(),
          Expanded(
            child: FutureBuilder<PainelAuditoria>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return ErrorState(error: snapshot.error!);
                }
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
          ),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (value) => setState(() => _index = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(LucideIcons.layoutDashboard),
          label: 'Resumo',
        ),
        NavigationDestination(
          icon: Icon(LucideIcons.landmark),
          label: 'Bens e extratos',
        ),
        NavigationDestination(icon: Icon(LucideIcons.users), label: 'Família'),
      ],
    ),
  );
}
