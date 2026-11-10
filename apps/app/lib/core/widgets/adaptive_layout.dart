import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';

class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsets? padding;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final horizontal = AppBreakpoints.isCompact(constraints.maxWidth)
          ? AppSpacing.mobileMargin
          : AppSpacing.wideMargin;
      return Align(
        alignment: alignment,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding:
                padding ?? EdgeInsets.fromLTRB(horizontal, 24, horizontal, 40),
            child: child,
          ),
        ),
      );
    },
  );
}

class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = 280,
    this.maxColumns = 3,
    this.spacing = AppSpacing.lg,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;
  final double spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final possible =
          ((constraints.maxWidth + spacing) / (minItemWidth + spacing)).floor();
      final columns = possible.clamp(1, maxColumns);
      final itemWidth =
          (constraints.maxWidth - spacing * (columns - 1)) / columns;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (final child in children)
            SizedBox(width: itemWidth, child: child),
        ],
      );
    },
  );
}

class MotionSurface extends StatefulWidget {
  const MotionSurface({
    super.key,
    required this.child,
    this.borderRadius = AppRadius.card,
    this.onTap,
    this.enabled = true,
  });

  final Widget child;
  final double borderRadius;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  State<MotionSurface> createState() => _MotionSurfaceState();
}

class _MotionSurfaceState extends State<MotionSurface> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  void _setHovered(bool value) {
    if (widget.enabled && _hovered != value) setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (widget.enabled && _pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : AppMotion.fast;
    final scale = _pressed ? 0.985 : 1.0;
    final highlighted = widget.enabled && (_hovered || _pressed);
    final offset = highlighted ? -2.0 : 0.0;
    return FocusableActionDetector(
      enabled: widget.enabled,
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      actions: widget.onTap == null
          ? const <Type, Action<Intent>>{}
          : <Type, Action<Intent>>{
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  widget.onTap!();
                  return null;
                },
              ),
            },
      mouseCursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: Listener(
          onPointerDown: (_) => _setPressed(true),
          onPointerUp: (_) => _setPressed(false),
          onPointerCancel: (_) => _setPressed(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: duration,
              curve: AppMotion.curve,
              transformAlignment: Alignment.center,
              transform: Matrix4.identity()
                ..translateByDouble(0, offset, 0, 1)
                ..scaleByDouble(scale, scale, 1, 1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                border: _focused
                    ? Border.all(color: AppColors.primary, width: 2)
                    : null,
                boxShadow: highlighted
                    ? const [
                        BoxShadow(
                          color: Color(0x160A2540),
                          offset: Offset(0, 8),
                          blurRadius: 22,
                        ),
                      ]
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class FluidEntrance extends StatelessWidget {
  const FluidEntrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.slow,
      curve: AppMotion.curve,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.border,
    this.color = const Color(0xEFFFFFFF),
  });

  final Widget child;
  final Border? border;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      border: border,
      boxShadow: const [
        BoxShadow(
          color: Color(0x0D0A2540),
          offset: Offset(0, -3),
          blurRadius: 12,
        ),
      ],
    ),
    child: child,
  );
}

Future<T?> showAdaptiveModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  if (MediaQuery.sizeOf(context).width >= AppBreakpoints.expanded) {
    return showDialog<T>(
      context: context,
      barrierColor: const Color(0x4D0F172A),
      builder: (dialogContext) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.88,
          ),
          child: builder(dialogContext),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: builder,
  );
}
