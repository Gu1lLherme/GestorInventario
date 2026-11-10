import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/auth/presentation/screens/auth_screen.dart';
import 'package:gestor_inventario_app/features/auth/presentation/screens/portal_screen.dart';
import 'package:gestor_inventario_app/features/inventories/presentation/screens/inventory_list_screen.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/asset_detail_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/audit_screen.dart';
import 'package:gestor_inventario_app/features/inventory/presentation/screens/inventory_area_screen.dart';
import 'package:gestor_inventario_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRouterRefresh extends ChangeNotifier {
  AuthRouterRefresh(Stream<AuthState> authChanges) {
    _subscription = authChanges.listen(
      (_) => notifyListeners(),
      onError: (_, _) => notifyListeners(),
    );
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createRouter(
  InventarioRepository repository, {
  Listenable? refreshListenable,
}) => GoRouter(
  initialLocation: '/',
  refreshListenable: refreshListenable,
  redirect: (context, state) {
    final location = state.matchedLocation;
    final publicRoute =
        location == '/login' || location == '/auth' || location == '/auditoria';
    final signedIn = repository.currentUser != null;
    if (location == '/') {
      return signedIn ? '/inventarios' : '/login';
    }
    if (!signedIn && !publicRoute) return '/auth';
    if (signedIn && location == '/auth') {
      return '/inventarios';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/login'),
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) =>
          _fluidPage(state: state, child: const PortalScreen()),
    ),
    GoRoute(
      path: '/auth',
      pageBuilder: (context, state) => _fluidPage(
        state: state,
        child: AuthScreen(repository: repository),
      ),
    ),
    GoRoute(
      path: '/inventarios',
      pageBuilder: (context, state) => _fluidPage(
        state: state,
        child: InventoryListScreen(repository: repository),
      ),
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) => _fluidPage(
        state: state,
        child: OnboardingScreen(repository: repository),
      ),
    ),
    GoRoute(
      path: '/inventario/:id/bens/:bemId',
      pageBuilder: (context, state) => _fluidPage(
        state: state,
        child: AssetDetailScreen(
          repository: repository,
          inventarioId: state.pathParameters['id']!,
          bemId: state.pathParameters['bemId']!,
        ),
      ),
    ),
    GoRoute(
      path: '/inventario/:id/:section',
      pageBuilder: (context, state) => _fluidPage(
        state: state,
        pageKey: ValueKey('inventory-area-${state.pathParameters['id']}'),
        child: InventoryAreaScreen(
          repository: repository,
          inventarioId: state.pathParameters['id']!,
          section: state.pathParameters['section']!,
        ),
      ),
    ),
    GoRoute(
      path: '/auditoria',
      pageBuilder: (context, state) {
        final token = state.uri.queryParameters['token'] ?? '';
        return _fluidPage(
          state: state,
          child: token.isEmpty
              ? const _InvalidTokenScreen()
              : AuditScreen(repository: repository, token: token),
        );
      },
    ),
  ],
  errorBuilder: (_, state) => Scaffold(
    body: Center(child: Text('Página não encontrada: ${state.uri.path}')),
  ),
);

CustomTransitionPage<void> _fluidPage({
  required GoRouterState state,
  required Widget child,
  LocalKey? pageKey,
}) => CustomTransitionPage<void>(
  key: pageKey ?? state.pageKey,
  transitionDuration: AppMotion.standard,
  reverseTransitionDuration: AppMotion.fast,
  child: child,
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(parent: animation, curve: AppMotion.curve);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.018),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  },
);

class _InvalidTokenScreen extends StatelessWidget {
  const _InvalidTokenScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: const SafeArea(
      child: ScreenBody(
        maxWidth: 720,
        children: [
          PageHeader(
            title: 'Auditoria familiar',
            subtitle: 'Não foi possível validar o acesso compartilhado.',
          ),
          EmptyState(
            title: 'Link inválido',
            message: 'O link não contém um token de auditoria válido.',
          ),
        ],
      ),
    ),
  );
}
