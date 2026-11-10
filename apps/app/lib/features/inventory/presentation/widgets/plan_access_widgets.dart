import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:lucide_icons/lucide_icons.dart';

Future<void> showUpgradePrompt(
  BuildContext context, {
  required InventarioRepository repository,
  required String feature,
  required String title,
  required String message,
}) async {
  final interested = await showAdaptiveModal<bool>(
    context: context,
    builder: (modalContext) => Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              LucideIcons.sparkles,
              color: AppColors.secondary,
              size: 28,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(message),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: () => Navigator.pop(modalContext, true),
            child: const Text('Tenho interesse'),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => Navigator.pop(modalContext, false),
            child: const Text('Agora não'),
          ),
        ],
      ),
    ),
  );
  if (interested != true || !context.mounted) return;
  try {
    await repository.registrarInteresseUpgrade(feature);
    if (context.mounted) {
      showMessage(
        context,
        'Interesse registrado. Avisaremos quando o plano completo estiver disponível.',
      );
    }
  } catch (_) {
    if (context.mounted) {
      showMessage(context, 'Não foi possível registrar o interesse agora.');
    }
  }
}

Future<String?> showManagedAssetSelector(
  BuildContext context, {
  required InventarioRepository repository,
  required String inventarioId,
  required List<Bem> assets,
}) async {
  final selected = await showAdaptiveModal<String>(
    context: context,
    builder: (modalContext) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          'Escolha o bem que deseja acompanhar',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'No plano gratuito, você pode registrar até 5 entradas e 5 saídas para um bem.',
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final asset in assets) ...[
          AppCard(
            onTap: () => Navigator.pop(modalContext, asset.id),
            child: Row(
              children: [
                const Icon(LucideIcons.landmark),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        asset.descricao,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(asset.tipo.replaceAll('_', ' ')),
                    ],
                  ),
                ),
                const Icon(LucideIcons.chevronRight),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        TextButton(
          onPressed: () => Navigator.pop(modalContext),
          child: const Text('Agora não'),
        ),
      ],
    ),
  );
  if (selected == null) return null;
  await repository.selecionarBemContabil(inventarioId, selected);
  return selected;
}

class TransactionQuota extends StatelessWidget {
  const TransactionQuota({super.key, required this.access});

  final AcessoPlano access;

  @override
  Widget build(BuildContext context) {
    if (access.premium) {
      return const StatusBadge(
        label: 'Plano completo',
        status: AppStatus.success,
      );
    }
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        StatusBadge(
          label: 'Entradas: ${access.entradasUsadas} de ${access.limitePorTipo}',
          status: access.podeAdicionarEntrada
              ? AppStatus.success
              : AppStatus.pending,
        ),
        StatusBadge(
          label: 'Saídas: ${access.saidasUsadas} de ${access.limitePorTipo}',
          status: access.podeAdicionarSaida
              ? AppStatus.success
              : AppStatus.pending,
        ),
      ],
    );
  }
}
