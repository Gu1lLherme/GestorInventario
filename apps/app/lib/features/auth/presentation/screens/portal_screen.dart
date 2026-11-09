import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

class PortalScreen extends StatefulWidget {
  const PortalScreen({super.key});

  @override
  State<PortalScreen> createState() => _PortalScreenState();
}

class _PortalScreenState extends State<PortalScreen> {
  final _token = TextEditingController();

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (AppBreakpoints.isExpanded(constraints.maxWidth)) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: ResponsiveContent(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 48,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Center(child: _brandBlock(context, true)),
                      ),
                      const SizedBox(width: 72),
                      Expanded(
                        flex: 7,
                        child: FluidEntrance(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _managerCard(context),
                              const SizedBox(height: AppSpacing.lg),
                              _familyCard(context),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return ScreenBody(
            children: [
              const SizedBox(height: 8),
              _brandBlock(context, false),
              ResponsiveGrid(
                minItemWidth: 300,
                maxColumns: 2,
                children: [_managerCard(context), _familyCard(context)],
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _brandBlock(BuildContext context, bool expanded) => FluidEntrance(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        BrandLogo(size: expanded ? 152 : 104),
        const SizedBox(height: 24),
        Text(
          'Gestor de Inventário',
          textAlign: TextAlign.center,
          style: expanded
              ? Theme.of(context).textTheme.displayMedium
              : Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            'Transparência financeira e fiduciária na gestão da herança.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    ),
  );

  Widget _managerCard(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(LucideIcons.shield, color: AppColors.primary),
        const SizedBox(height: 14),
        Text(
          'Sou Inventariante',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        const Text(
          'Administre o espólio, declare ativos e preste contas com segurança.',
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: () => context.go('/auth'),
          icon: const Icon(LucideIcons.arrowRight),
          label: const Text('Criar ou acessar inventário'),
        ),
      ],
    ),
  );

  Widget _familyCard(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(LucideIcons.eye, color: AppColors.tertiary),
        const SizedBox(height: 14),
        Text(
          'Acesso da Família',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const StatusBadge(label: 'Somente leitura', status: AppStatus.success),
        const SizedBox(height: 8),
        const Text(
          'Use o token compartilhado pelo inventariante para auditar o patrimônio.',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _token,
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
            LengthLimitingTextInputFormatter(64),
          ],
          decoration: const InputDecoration(
            labelText: 'Token de auditoria',
            prefixIcon: Icon(LucideIcons.keyRound),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            final token = _token.text.trim();
            final error = AppValidators.auditToken(token);
            if (error != null) {
              return showMessage(context, error);
            }
            context.go('/auditoria?token=${Uri.encodeQueryComponent(token)}');
          },
          icon: const Icon(LucideIcons.unlock),
          label: const Text('Visualizar patrimônio'),
        ),
      ],
    ),
  );
}
