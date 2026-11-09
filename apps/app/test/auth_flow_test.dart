import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/core/auth/auth_error_message.dart';
import 'package:gestor_inventario_app/core/router/app_router.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('traduz erros conhecidos de autenticação', () {
    expect(
      authErrorMessage(
        const AuthApiException(
          'Email not confirmed',
          statusCode: '400',
          code: 'email_not_confirmed',
        ),
      ),
      'Confirme seu e-mail antes de entrar.',
    );
    expect(
      authErrorMessage(
        const AuthApiException(
          'Rate limit',
          statusCode: '429',
          code: 'over_email_send_rate_limit',
        ),
      ),
      contains('limite de e-mails'),
    );
  });

  test('atualiza o roteador quando o estado de autenticação muda', () async {
    final controller = StreamController<AuthState>();
    final refresh = AuthRouterRefresh(controller.stream);
    var notifications = 0;
    refresh.addListener(() => notifications++);

    controller.add(const AuthState(AuthChangeEvent.signedOut, null));
    await Future<void>.delayed(Duration.zero);

    expect(notifications, 1);
    refresh.dispose();
    await controller.close();
  });

  test('expõe somente a rota canônica de inventários', () {
    final repository = InventarioRepository(
      SupabaseClient(
        'https://example.supabase.co',
        'test-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      ),
    );
    final router = createRouter(repository);
    addTearDown(router.dispose);

    final paths = router.configuration.routes
        .whereType<GoRoute>()
        .map((route) => route.path)
        .toList();
    expect(paths, contains('/inventarios'));
    expect(paths, isNot(contains('/meus-inventarios')));
  });
}
