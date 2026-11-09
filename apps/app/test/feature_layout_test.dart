import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/auth/presentation/screens/portal_screen.dart';
import 'package:gestor_inventario_app/features/inventories/presentation/screens/inventory_list_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/widgets/dashboard_charts.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:lucide_icons/lucide_icons.dart';

void main() {
  Future<void> pumpAt(WidgetTester tester, Size size, Widget child) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: child));
    await tester.pumpAndSettle();
  }

  testWidgets('portal centraliza a marca no painel esquerdo do desktop', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1440, 900), const PortalScreen());

    final logoCenter = tester.getCenter(find.byType(BrandLogo));
    final titleCenter = tester.getCenter(find.text('Gestor de Inventário'));
    expect((logoCenter.dx - titleCenter.dx).abs(), lessThan(1));
    expect(titleCenter.dx, lessThan(720));
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Sou Inventariante'), findsOneWidget);
    expect(find.text('Acesso da Família'), findsOneWidget);
  });

  testWidgets('card de inventário mantém título e ação uniformes', (
    tester,
  ) async {
    final inventory = Inventario(
      id: 'inv-1',
      nomeFalecido: 'Maria da Silva',
      cpfFalecido: '00000000000',
      dataObito: DateTime(2025),
      regimeBens: 'comunhao_parcial',
      statusPagamento: true,
      onboardingConcluido: true,
    );
    await pumpAt(
      tester,
      const Size(390, 844),
      Scaffold(
        body: Center(
          child: SizedBox(
            width: 342,
            child: InventorySummaryCard(item: inventory, onOpen: _noop),
          ),
        ),
      ),
    );

    final title = find.text('Espólio de Maria da Silva');
    final icon = find.byIcon(LucideIcons.landmark);
    final button = find.widgetWithText(ElevatedButton, 'Acessar gestão');
    expect(title, findsOneWidget);
    expect(button, findsOneWidget);
    expect(
      tester.getTopLeft(title).dx,
      greaterThan(tester.getTopLeft(icon).dx),
    );
    expect(tester.getSize(button).width, greaterThan(280));
    expect(tester.getSize(find.byType(InventorySummaryCard)).height, 232);
  });

  testWidgets('gráficos se adaptam sem overflow em smartphone e tablet', (
    tester,
  ) async {
    final now = DateTime.now();
    final assets = [
      const Bem(
        id: 'bem-1',
        inventarioId: 'inv-1',
        natureza: 'ativo',
        tipo: 'imovel',
        descricao: 'Casa',
        valor: 500000,
      ),
      const Bem(
        id: 'bem-2',
        inventarioId: 'inv-1',
        natureza: 'ativo',
        tipo: 'investimento',
        descricao: 'Aplicação',
        valor: 120000,
      ),
    ];
    final transactions = [
      Transacao(
        id: 'txn-1',
        inventarioId: 'inv-1',
        tipo: 'receita',
        categoria: 'aluguel',
        titulo: 'Aluguel',
        valor: 2500,
        dataTransacao: now,
      ),
      Transacao(
        id: 'txn-2',
        inventarioId: 'inv-1',
        tipo: 'despesa',
        categoria: 'imposto',
        titulo: 'Imposto',
        valor: 700,
        dataTransacao: now,
      ),
    ];

    for (final size in const [
      Size(390, 844),
      Size(768, 1024),
      Size(1440, 900),
    ]) {
      await pumpAt(
        tester,
        size,
        Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                AssetDistributionChart(items: assets),
                const SizedBox(height: 24),
                CashFlowChart(transactions: transactions),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Composição dos ativos'), findsOneWidget);
      expect(find.text('Fluxo financeiro'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}

void _noop() {}
