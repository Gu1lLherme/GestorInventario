import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/features/inventories/presentation/screens/inventory_list_screen.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('lista vazia abre o onboarding sem clique adicional', (
    tester,
  ) async {
    final repository = _EmptyInventoryRepository();
    final router = GoRouter(
      initialLocation: '/inventarios',
      routes: [
        GoRoute(
          path: '/inventarios',
          builder: (_, _) => InventoryListScreen(repository: repository),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const Scaffold(body: Text('Onboarding aberto')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Onboarding aberto'), findsOneWidget);
    expect(repository.loadCalls, 1);
  });
}

class _EmptyInventoryRepository extends InventarioRepository {
  _EmptyInventoryRepository()
    : super(
        SupabaseClient(
          'https://example.supabase.co',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  int loadCalls = 0;

  @override
  Future<List<Inventario>> listarInventarios() async {
    loadCalls++;
    return const [];
  }

  @override
  Future<bool> temPlanoPremium() async => false;
}
