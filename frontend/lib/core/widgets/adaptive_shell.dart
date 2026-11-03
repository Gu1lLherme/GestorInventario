import 'package:flutter/material.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/widgets/adaptive_layout.dart';
import 'package:frontend/core/widgets/app_widgets.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AdaptiveDestination {
  const AdaptiveDestination({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class AdaptiveInventoryShell extends StatefulWidget {
  const AdaptiveInventoryShell({
    super.key,
    required this.title,
    required this.selectedIndex,
    required this.destinations,
    required this.onDestinationSelected,
    required this.body,
    this.topBanner,
    this.onAccountPressed,
  });

  final String title;
  final int selectedIndex;
  final List<AdaptiveDestination> destinations;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final Widget? topBanner;
  final VoidCallback? onAccountPressed;

  @override
  State<AdaptiveInventoryShell> createState() => _AdaptiveInventoryShellState();
}

class _AdaptiveInventoryShellState extends State<AdaptiveInventoryShell> {
  int _previousIndex = 0;

  @override
  void didUpdateWidget(covariant AdaptiveInventoryShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _previousIndex = oldWidget.selectedIndex;
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (AppBreakpoints.isExpanded(constraints.maxWidth)) {
        return _buildExpanded(context);
      }
      return _buildCompact(context);
    },
  );

  Widget _buildExpanded(BuildContext context) => Scaffold(
    body: Row(
      children: [
        SizedBox(
          width: 256,
          child: _Sidebar(
            selectedIndex: widget.selectedIndex,
            destinations: widget.destinations,
            onDestinationSelected: widget.onDestinationSelected,
            onAccountPressed: widget.onAccountPressed,
          ),
        ),
        const VerticalDivider(width: 1, color: AppColors.border),
        Expanded(
          child: Column(
            children: [
              GlassSurface(
                border: const Border(
                  bottom: BorderSide(color: AppColors.border),
                ),
                child: SizedBox(
                  height: 72,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        if (widget.onAccountPressed != null)
                          IconButton(
                            tooltip: 'Inventários',
                            onPressed: widget.onAccountPressed,
                            icon: const Icon(LucideIcons.user),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.topBanner != null) widget.topBanner!,
              Expanded(child: _animatedBody(context)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildCompact(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
      flexibleSpace: const GlassSurface(child: SizedBox.expand()),
      actions: [
        if (widget.onAccountPressed != null)
          IconButton(
            tooltip: 'Inventários',
            onPressed: widget.onAccountPressed,
            icon: const Icon(LucideIcons.user),
          ),
      ],
    ),
    body: Column(
      children: [
        if (widget.topBanner != null) widget.topBanner!,
        Expanded(child: _animatedBody(context)),
      ],
    ),
    bottomNavigationBar: GlassSurface(
      border: const Border(top: BorderSide(color: AppColors.border)),
      child: NavigationBar(
        selectedIndex: widget.selectedIndex,
        onDestinationSelected: widget.onDestinationSelected,
        destinations: [
          for (final destination in widget.destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              label: destination.label,
            ),
        ],
      ),
    ),
  );

  Widget _animatedBody(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final forward = widget.selectedIndex >= _previousIndex;
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : AppMotion.standard,
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.curve,
      transitionBuilder: (child, animation) {
        final offset = Tween<Offset>(
          begin: Offset(forward ? 0.025 : -0.025, 0),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: offset, child: child),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(widget.selectedIndex),
        child: widget.body,
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selectedIndex,
    required this.destinations,
    required this.onDestinationSelected,
    this.onAccountPressed,
  });

  final int selectedIndex;
  final List<AdaptiveDestination> destinations;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback? onAccountPressed;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.surface,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                BrandLogo(size: 48),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Gestor de\nInventário',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 15,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 36),
            for (var index = 0; index < destinations.length; index++) ...[
              _SidebarDestination(
                destination: destinations[index],
                selected: selectedIndex == index,
                onTap: () => onDestinationSelected(index),
              ),
              const SizedBox(height: 8),
            ],
            const Spacer(),
            if (onAccountPressed != null)
              _SidebarDestination(
                destination: const AdaptiveDestination(
                  icon: LucideIcons.chevronLeft,
                  label: 'Meus inventários',
                ),
                selected: false,
                onTap: onAccountPressed!,
              ),
          ],
        ),
      ),
    ),
  );
}

class _SidebarDestination extends StatelessWidget {
  const _SidebarDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AdaptiveDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MotionSurface(
    borderRadius: AppRadius.control,
    onTap: onTap,
    child: AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.fast,
      curve: AppMotion.curve,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        children: [
          Icon(
            destination.icon,
            size: 20,
            color: selected ? Colors.white : AppColors.muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              destination.label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? Colors.white : AppColors.neutral,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
