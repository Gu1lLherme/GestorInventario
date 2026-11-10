import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/features/auth/presentation/screens/portal_screen.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/inventory_area_screen.dart';
import 'package:gestor_inventario_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  test('cotas freemium são separadas por tipo de lançamento', () {
    const access = AcessoPlano(
      premium: false,
      entradasUsadas: 5,
      saidasUsadas: 4,
      limitePorTipo: 5,
      bemContabilFreemiumId: 'bem-1',
    );

    expect(access.possuiBemSelecionado, isTrue);
    expect(access.podeAdicionarEntrada, isFalse);
    expect(access.podeAdicionarSaida, isTrue);
  });

  test('plano premium ignora as cotas do plano gratuito', () {
    const access = AcessoPlano(
      premium: true,
      entradasUsadas: 20,
      saidasUsadas: 20,
      limitePorTipo: 5,
    );

    expect(access.podeAdicionarEntrada, isTrue);
    expect(access.podeAdicionarSaida, isTrue);
  });

  testWidgets('toque pressionado aplica o realce do hover', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              height: 80,
              child: MotionSurface(onTap: _noop, child: Text('Ação')),
            ),
          ),
        ),
      ),
    );

    BoxDecoration decoration() =>
        tester
                .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                .decoration!
            as BoxDecoration;

    expect(decoration().boxShadow, isNull);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Ação')),
    );
    await tester.pump(AppMotion.fast);
    expect(decoration().boxShadow, isNotEmpty);
    await gesture.up();
    await tester.pump(AppMotion.fast);
    expect(decoration().boxShadow, isNull);
  });

  testWidgets('onboarding mobile usa trilha escura e avanço verde', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: OnboardingScreen(repository: _TestRepository()),
      ),
    );
    await tester.pumpAndSettle();

    final progress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(progress.backgroundColor, AppColors.primary);
    expect(progress.valueColor!.value, AppColors.secondary);

    await tester.ensureVisible(find.text('Comunhão parcial'));
    await tester.tap(find.text('Comunhão parcial'));
    await tester.pumpAndSettle();
    expect(
      find.text('Em geral, considera os bens adquiridos durante a relação.'),
      findsWidgets,
    );
  });

  testWidgets('portal fica ocioso depois das animações de entrada', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const PortalScreen()),
    );
    await tester.pumpAndSettle();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('abas internas carregam sob demanda e preservam estado', (
    tester,
  ) async {
    final repository = _NavigationRepository();

    Future<void> pumpSection(String section) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: InventoryAreaScreen(
          key: const Key('inventory-area'),
          repository: repository,
          inventarioId: 'inventario-1',
          section: section,
        ),
      ),
    );

    await pumpSection('home');
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 1);
    expect(repository.assetCalls, 0);

    await pumpSection('bens');
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 1);
    expect(repository.assetCalls, 1);

    await pumpSection('home');
    await tester.pumpAndSettle();
    expect(repository.dashboardCalls, 1);
    expect(repository.assetCalls, 1);
  });
}

void _noop() {}

class _TestRepository extends InventarioRepository {
  _TestRepository()
    : super(
        SupabaseClient(
          'https://example.supabase.co',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  @override
  Future<List<Inventario>> listarInventarios() async => const [];

  @override
  Future<bool> temPlanoPremium() async => false;
}

class _NavigationRepository extends _TestRepository {
  int dashboardCalls = 0;
  int assetCalls = 0;

  @override
  Future<DashboardInventario> obterDashboard(String inventarioId) async {
    dashboardCalls++;
    return DashboardInventario(
      resumo: ResumoInventario(
        inventarioId: inventarioId,
        nomeFalecido: 'Pessoa Teste',
        totalBens: 0,
        totalDividas: 0,
        patrimonioLiquido: 0,
        entradasMesAtual: 0,
        saidasMesAtual: 0,
        saldoCaixaTotal: 0,
      ),
      bens: const [],
      transacoes: const [],
      acesso: const AcessoPlano(
        premium: false,
        entradasUsadas: 0,
        saidasUsadas: 0,
        limitePorTipo: 5,
      ),
    );
  }

  @override
  Future<List<Bem>> listarBens(String inventarioId) async {
    assetCalls++;
    return const [];
  }
}
