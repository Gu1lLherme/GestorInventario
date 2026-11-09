import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/forms/forms.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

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
          PageHeader(
            title: 'Família e participantes',
            subtitle:
                '${items.length} integrantes • Gestão transparente de acessos',
            actions: [
              if (!readOnly)
                ElevatedButton.icon(
                  onPressed: () => _form(),
                  icon: const Icon(LucideIcons.plus),
                  label: const Text('Adicionar familiar'),
                ),
              if (!readOnly)
                OutlinedButton.icon(
                  onPressed: () => context.go('/meus-inventarios'),
                  icon: const Icon(LucideIcons.chevronLeft),
                  label: const Text('Meus inventários'),
                ),
            ],
          ),
          if (items.isEmpty)
            const EmptyState(
              title: 'Nenhum familiar',
              message: 'Adicione os participantes do espólio.',
            ),
          if (items.isNotEmpty) _familyContent(items),
        ],
      );
    },
  );

  Widget _familyContent(List<Herdeiro> items) => LayoutBuilder(
    builder: (context, constraints) {
      final members = ResponsiveGrid(
        minItemWidth: 300,
        maxColumns: 2,
        children: [for (final item in items) _participantCard(context, item)],
      );
      if (!readOnly && constraints.maxWidth >= 900) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 340, child: _auditLinkCard(context)),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: members),
          ],
        );
      }
      return Column(
        children: [
          if (!readOnly) ...[
            _auditLinkCard(context),
            const SizedBox(height: AppSpacing.lg),
          ],
          members,
        ],
      );
    },
  );

  Widget _auditLinkCard(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(LucideIcons.keyRound, color: AppColors.tertiary),
        const SizedBox(height: 8),
        Text(
          'Link de auditoria familiar',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Text('Acesso seguro somente leitura para os herdeiros.'),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () async {
            final token =
                widget.auditToken ?? (await _summaryFuture!).tokenAuditoria;
            if (token == null || token.isEmpty) {
              if (context.mounted) {
                showMessage(context, 'Token ainda não disponível.');
              }
              return;
            }
            final url = Uri.base.resolve('/auditoria?token=$token').toString();
            await Clipboard.setData(ClipboardData(text: url));
            if (context.mounted) showMessage(context, 'Link copiado.');
          },
          icon: const Icon(LucideIcons.share2),
          label: const Text('Gerar e copiar link'),
        ),
      ],
    ),
  );

  Widget _participantCard(BuildContext context, Herdeiro item) => AppCard(
    child: Row(
      children: [
        CircleAvatar(
          child: Text(item.nome.isEmpty ? '?' : item.nome[0].toUpperCase()),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.nome, style: Theme.of(context).textTheme.titleMedium),
              Text(item.email ?? kinshipTypes[item.parentesco] ?? 'Familiar'),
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
  );
}
