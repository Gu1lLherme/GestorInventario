import 'dart:math' as math;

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
  bool _tokenHasRequiredLength = false;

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
        BrandLogo(size: expanded ? 152 : 104, elevated: true),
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

  Widget _managerCard(BuildContext context) => _PortalCardWave(
    key: const Key('manager-card-wave'),
    phase: 0,
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.shield, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Sou Inventariante',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Administre o espólio, declare ativos e preste contas com segurança.',
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: _PortalHoverAction(
              key: const Key('manager-action-hover'),
              child: ElevatedButton.icon(
                onPressed: () => context.go('/auth'),
                icon: const Icon(LucideIcons.arrowRight),
                label: const Text('Criar ou acessar inventário'),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _familyCard(BuildContext context) => _PortalCardWave(
    key: const Key('family-card-wave'),
    phase: math.pi,
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.eye, color: AppColors.tertiary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Acesso da Família',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Use o token compartilhado para consultar o patrimônio em modo somente leitura.',
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final input = TextField(
                controller: _token,
                autocorrect: false,
                enableSuggestions: false,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  LengthLimitingTextInputFormatter(
                    AppValidators.auditTokenLength,
                  ),
                ],
                onChanged: (value) {
                  final ready = AppValidators.auditToken(value) == null;
                  if (ready != _tokenHasRequiredLength) {
                    setState(() => _tokenHasRequiredLength = ready);
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Token de auditoria',
                  prefixIcon: Icon(LucideIcons.keyRound),
                ),
              );
              final button = _PortalHoverAction(
                key: const Key('audit-action-hover'),
                enabled: _tokenHasRequiredLength,
                child: OutlinedButton.icon(
                  onPressed: _tokenHasRequiredLength ? _openAudit : null,
                  icon: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppMotion.fast,
                    child: Icon(
                      _tokenHasRequiredLength
                          ? LucideIcons.unlock
                          : LucideIcons.lock,
                      key: ValueKey(_tokenHasRequiredLength),
                    ),
                  ),
                  label: const Text('Visualizar patrimônio'),
                ),
              );
              if (constraints.maxWidth >= 520) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: input),
                    const SizedBox(width: AppSpacing.sm),
                    button,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  input,
                  const SizedBox(height: AppSpacing.sm),
                  button,
                ],
              );
            },
          ),
        ],
      ),
    ),
  );

  void _openAudit() {
    final token = _token.text.trim();
    final error = AppValidators.auditToken(token);
    if (error != null) return showMessage(context, error);
    context.go('/auditoria?token=${Uri.encodeQueryComponent(token)}');
  }
}

class _PortalHoverAction extends StatefulWidget {
  const _PortalHoverAction({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  State<_PortalHoverAction> createState() => _PortalHoverActionState();
}

class _PortalHoverActionState extends State<_PortalHoverAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final highlighted = widget.enabled && _hovered;
    final offset = highlighted && !reduceMotion ? -2.0 : 0.0;
    final scale = highlighted && !reduceMotion ? 1.008 : 1.0;
    return MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: widget.enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : AppMotion.fast,
        curve: AppMotion.curve,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(0, offset, 0, 1)
          ..scaleByDouble(scale, scale, 1, 1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.control),
          boxShadow: highlighted
              ? const [
                  BoxShadow(
                    color: Color(0x240A2540),
                    offset: Offset(0, 8),
                    blurRadius: 18,
                  ),
                ]
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}

class _PortalCardWave extends StatefulWidget {
  const _PortalCardWave({super.key, required this.child, required this.phase});

  final Widget child;
  final double phase;

  @override
  State<_PortalCardWave> createState() => _PortalCardWaveState();
}

class _PortalCardWaveState extends State<_PortalCardWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6800),
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final wave = math.sin((_controller.value * math.pi * 2) + widget.phase);
        return Transform.translate(offset: Offset(0, wave * 3), child: child);
      },
    );
  }
}
