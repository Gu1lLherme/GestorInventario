import 'package:flutter/material.dart';
import 'package:frontend/features/auth/access_screens.dart';
import 'package:frontend/features/inventories/inventory_list_screen.dart';
import 'package:frontend/features/inventory/inventory_screens.dart';
import 'package:frontend/features/onboarding/onboarding_screen.dart';
import 'package:frontend/repositories/inventario_repository.dart';
import 'package:go_router/go_router.dart';

GoRouter createRouter(InventarioRepository repository) => GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final publicRoute =
        state.matchedLocation == '/login' ||
        state.matchedLocation == '/auth' ||
        state.matchedLocation == '/auditoria';
    final signedIn = repository.currentUser != null;
    if (!signedIn && !publicRoute) return '/auth';
    if (signedIn && state.matchedLocation == '/auth') {
      return '/meus-inventarios';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/login'),
    GoRoute(path: '/login', builder: (_, _) => const PortalScreen()),
    GoRoute(
      path: '/auth',
      builder: (_, _) => AuthScreen(repository: repository),
    ),
    GoRoute(
      path: '/meus-inventarios',
      builder: (_, _) => InventoryListScreen(repository: repository),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (_, _) => OnboardingScreen(repository: repository),
    ),
    GoRoute(
      path: '/inventario/:id/bens/:bemId',
      builder: (_, state) => AssetDetailScreen(
        repository: repository,
        inventarioId: state.pathParameters['id']!,
        bemId: state.pathParameters['bemId']!,
      ),
    ),
    GoRoute(
      path: '/inventario/:id/:section',
      builder: (_, state) => InventoryAreaScreen(
        repository: repository,
        inventarioId: state.pathParameters['id']!,
        section: state.pathParameters['section']!,
      ),
    ),
    GoRoute(
      path: '/auditoria',
      builder: (_, state) {
        final token = state.uri.queryParameters['token'] ?? '';
        if (token.isEmpty) return const _InvalidTokenScreen();
        return AuditScreen(repository: repository, token: token);
      },
    ),
  ],
  errorBuilder: (_, state) => Scaffold(
    body: Center(child: Text('Página não encontrada: ${state.uri.path}')),
  ),
);

class _InvalidTokenScreen extends StatelessWidget {
  const _InvalidTokenScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Auditoria familiar')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('O link não contém um token de auditoria válido.'),
      ),
    ),
  );
}
