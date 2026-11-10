import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_shell.dart';
import 'package:lucide_icons/lucide_icons.dart';

void main() {
  const destinations = [
    AdaptiveDestination(icon: LucideIcons.home, label: 'Início'),
    AdaptiveDestination(icon: LucideIcons.landmark, label: 'Bens'),
    AdaptiveDestination(icon: LucideIcons.users, label: 'Família'),
    AdaptiveDestination(icon: LucideIcons.settings, label: 'Ajustes'),
  ];

  Future<void> pumpAt(
    WidgetTester tester,
    Size size,
    Widget child, {
    bool disableAnimations = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            disableAnimations: disableAnimations,
          ),
          child: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shell usa barra inferior em 390 e 768 pixels', (tester) async {
    for (final size in const [Size(390, 844), Size(768, 1024)]) {
      await pumpAt(
        tester,
        size,
        AdaptiveInventoryShell(
          title: 'Início',
          selectedIndex: 0,
          destinations: destinations,
          onDestinationSelected: (_) {},
          body: const ColoredBox(color: Colors.white),
        ),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Meus inventários'), findsNothing);
    }
  });

  testWidgets('shell usa sidebar nas larguras desktop', (tester) async {
    for (final size in const [Size(1366, 768), Size(1920, 1080)]) {
      await pumpAt(
        tester,
        size,
        AdaptiveInventoryShell(
          title: 'Início',
          selectedIndex: 0,
          destinations: destinations,
          onDestinationSelected: (_) {},
          body: const ColoredBox(color: Colors.white),
        ),
      );
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Meus inventários'), findsNothing);
    }
  });

  testWidgets('grid cresce de uma para três colunas', (tester) async {
    Future<List<double>> positions(Size size) async {
      await pumpAt(
        tester,
        size,
        const Scaffold(
          body: ResponsiveContent(
            child: ResponsiveGrid(
              minItemWidth: 280,
              maxColumns: 3,
              children: [
                SizedBox(key: Key('one'), height: 80),
                SizedBox(key: Key('two'), height: 80),
                SizedBox(key: Key('three'), height: 80),
              ],
            ),
          ),
        ),
      );
      return [
        tester.getTopLeft(find.byKey(const Key('one'))).dy,
        tester.getTopLeft(find.byKey(const Key('two'))).dy,
        tester.getTopLeft(find.byKey(const Key('three'))).dy,
      ];
    }

    final compact = await positions(const Size(390, 844));
    expect(compact[0] < compact[1] && compact[1] < compact[2], isTrue);

    final expanded = await positions(const Size(1440, 900));
    expect(expanded.toSet().length, 1);
  });

  testWidgets('movimento respeita preferência de animações reduzidas', (
    tester,
  ) async {
    await pumpAt(
      tester,
      const Size(390, 844),
      const Scaffold(
        body: MotionSurface(child: SizedBox(width: 100, height: 100)),
      ),
      disableAnimations: true,
    );
    final containers = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    expect(
      containers.any((widget) => widget.duration == Duration.zero),
      isTrue,
    );
  });
}
