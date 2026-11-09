import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/auth/presentation/screens/portal_screen.dart';
import 'package:gestor_inventario_app/features/inventories/presentation/screens/inventory_list_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/widgets/dashboard_charts.dart';
import 'package:gestor_inventario_app/features/onboarding/presentation/widgets/onboarding_steps.dart';
import 'package:gestor_inventario_app/features/onboarding/domain/onboarding_drafts.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:lucide_icons/lucide_icons.dart';

void main() {
  Future<void> pumpAt(WidgetTester tester, Size size, Widget child) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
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
    final logoDecoration = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(BrandLogo),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((logoDecoration.decoration as BoxDecoration).boxShadow, isNotEmpty);
  });

  testWidgets('portal habilita auditoria somente com UUID completo', (
    tester,
  ) async {
    await pumpAt(tester, const Size(390, 844), const PortalScreen());

    final action = find.widgetWithText(OutlinedButton, 'Visualizar patrimônio');
    expect(tester.widget<OutlinedButton>(action).onPressed, isNull);
    expect(find.byIcon(LucideIcons.lock), findsOneWidget);
    expect(find.byIcon(LucideIcons.unlock), findsNothing);

    await tester.enterText(
      find.byType(TextField),
      '123e4567-e89b-12d3-a456-42661417400',
    );
    await tester.pump();
    expect(tester.widget<OutlinedButton>(action).onPressed, isNull);

    await tester.enterText(
      find.byType(TextField),
      '123e4567-e89b-12d3-a456-426614174000',
    );
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(action).onPressed, isNotNull);
    expect(find.byIcon(LucideIcons.lock), findsNothing);
    expect(find.byIcon(LucideIcons.unlock), findsOneWidget);

    final titleCenter = tester.getCenter(find.text('Acesso da Família'));
    final iconCenter = tester.getCenter(find.byIcon(LucideIcons.eye));
    expect((titleCenter.dy - iconCenter.dy).abs(), lessThan(2));
  });

  testWidgets('botão do portal se eleva ao passar o mouse', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const PortalScreen()),
    );
    await tester.pump(AppMotion.slow);

    final hoverTarget = find.byKey(const Key('manager-action-hover'));
    final button = find.widgetWithText(
      ElevatedButton,
      'Criar ou acessar inventário',
    );
    final hoverDecoration = find
        .descendant(of: hoverTarget, matching: find.byType(AnimatedContainer))
        .first;
    expect(
      (tester.widget<AnimatedContainer>(hoverDecoration).decoration
              as BoxDecoration)
          .boxShadow,
      isNull,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(button));
    await tester.pump(AppMotion.fast);

    expect(
      (tester.widget<AnimatedContainer>(hoverDecoration).decoration
              as BoxDecoration)
          .boxShadow,
      isNotEmpty,
    );
    await mouse.removePointer();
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

  testWidgets('etapa de bens se adapta às três larguras sem overflow', (
    tester,
  ) async {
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
            child: OnboardingAssetStep(
              assets: const [],
              onAssetAdded: (_) {},
              onAssetRemoved: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('Categoria*'), findsOneWidget);
      expect(find.text('Endereço (opcional)'), findsOneWidget);
      expect(find.text('Adicionar bem'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('etapa de família aceita mais de um familiar', (tester) async {
    await pumpAt(tester, const Size(390, 844), const _FamilyHarness());

    Future<void> addFamily(String name) async {
      final addButton = find.widgetWithText(
        OutlinedButton,
        'Adicionar familiar',
      );
      await tester.ensureVisible(addButton);
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Nome*'), name);
      final saveButton = find.widgetWithText(ElevatedButton, 'Salvar familiar');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();
    }

    await addFamily('Ana Silva');
    expect(find.text('Familiares (1)'), findsOneWidget);
    await addFamily('Bruno Silva');
    expect(find.text('Familiares (2)'), findsOneWidget);
    expect(find.text('Ana Silva'), findsOneWidget);
    expect(find.text('Bruno Silva'), findsOneWidget);
  });
}

void _noop() {}

class _FamilyHarness extends StatefulWidget {
  const _FamilyHarness();

  @override
  State<_FamilyHarness> createState() => _FamilyHarnessState();
}

class _FamilyHarnessState extends State<_FamilyHarness> {
  final _name = TextEditingController();
  final _cpf = TextEditingController();
  final _family = <OnboardingFamilyDraft>[];

  @override
  void dispose() {
    _name.dispose();
    _cpf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        child: OnboardingFamilyStep(
          inventorName: _name,
          inventorCpf: _cpf,
          family: _family,
          onFamilyAdded: (member) => setState(() => _family.add(member)),
          onFamilyRemoved: (index) => setState(() => _family.removeAt(index)),
        ),
      ),
    ),
  );
}
