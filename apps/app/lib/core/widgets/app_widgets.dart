import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:lucide_icons/lucide_icons.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 96, this.elevated = false});

  final double size;
  final bool elevated;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Logo do Gestor de Inventário',
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: elevated
            ? const [
                BoxShadow(
                  color: Color(0x330A2540),
                  offset: Offset(0, 14),
                  blurRadius: 30,
                ),
              ]
            : null,
      ),
      child: Image.asset(
        'assets/branding/logo_gestor_inventario.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    ),
  );
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MotionSurface(
    onTap: onTap,
    child: Card(
      child: Padding(padding: padding, child: child),
    ),
  );
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final heading = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!),
                ],
              ],
            ),
          ),
        ],
      );
      if (actions.isEmpty) return heading;

      final actionBar = Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        alignment: WrapAlignment.end,
        children: actions,
      );
      if (constraints.maxWidth >= 760) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: heading),
            const SizedBox(width: AppSpacing.lg),
            actionBar,
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          const SizedBox(height: AppSpacing.md),
          Align(alignment: Alignment.centerLeft, child: actionBar),
        ],
      );
    },
  );
}

class ScreenBody extends StatelessWidget {
  const ScreenBody({
    super.key,
    required this.children,
    this.padding,
    this.maxWidth = AppSpacing.maxContentWidth,
  });

  final List<Widget> children;
  final EdgeInsets? padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final horizontal = constraints.maxWidth >= AppBreakpoints.compact
          ? AppSpacing.wideMargin
          : AppSpacing.mobileMargin;
      final contentWidth = constraints.maxWidth.clamp(0.0, maxWidth);
      return Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: contentWidth,
          height: constraints.maxHeight,
          child: ListView.separated(
            padding:
                padding ?? EdgeInsets.fromLTRB(horizontal, 24, horizontal, 40),
            itemCount: children.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (_, index) => children[index],
          ),
        ),
      );
    },
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        const Icon(LucideIcons.inbox, size: 36, color: AppColors.muted),
        const SizedBox(height: 12),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}

enum AppStatus { success, warning, pending, danger }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.status = AppStatus.pending,
  });

  final String label;
  final AppStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      AppStatus.success => (AppColors.secondarySoft, AppColors.secondary),
      AppStatus.warning => (AppColors.tertiarySoft, AppColors.tertiary),
      AppStatus.pending => (AppColors.hover, AppColors.pending),
      AppStatus.danger => (AppColors.dangerSoft, AppColors.danger),
    };
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.alertCircle,
            color: AppColors.danger,
            size: 36,
          ),
          const SizedBox(height: 12),
          Text(
            'Não foi possível carregar os dados.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(error.toString(), textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ],
        ],
      ),
    ),
  );
}

class AuditBanner extends StatelessWidget {
  const AuditBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.neutral,
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
    child: const Row(
      children: [
        Icon(LucideIcons.shieldCheck, color: AppColors.secondary),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Modo Auditoria Familiar • Somente Leitura',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

Future<bool> confirmDelete(BuildContext context, String label) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Excluir $label? Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Excluir',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    ) ??
    false;

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
