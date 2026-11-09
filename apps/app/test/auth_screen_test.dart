import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
import 'package:gestor_inventario_app/features/auth/presentation/screens/auth_screen.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('mobile exibe todos os requisitos da senha sem overflow', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _PendingAuthRepository();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AuthScreen(repository: repository),
      ),
    );

    expect(find.text('A senha deve conter:'), findsNothing);
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();

    expect(find.text('A senha deve conter:'), findsOneWidget);
    expect(find.text('8 ou mais caracteres'), findsOneWidget);
    expect(find.text('Uma letra maiúscula'), findsOneWidget);
    expect(find.text('Uma letra minúscula'), findsOneWidget);
    expect(find.text('Um caractere especial'), findsOneWidget);
    expect(find.byIcon(LucideIcons.circle), findsNWidgets(4));
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Senha segura'),
      'Senha@123',
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(LucideIcons.checkCircle2), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('submissão troca o texto por loading branco', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(768, 1024);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _PendingAuthRepository();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AuthScreen(repository: repository),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Seu melhor e-mail'),
      'pessoa@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Senha segura'),
      'Senha@123',
    );
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    expect(repository.signInCalls, 1);
    expect(find.byKey(const ValueKey('auth-loading')), findsOneWidget);
    expect(find.byType(MotionSurface), findsOneWidget);
    final progress = tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: find.byKey(const ValueKey('auth-loading')),
        matching: find.byType(CircularProgressIndicator),
      ),
    );
    expect(progress.color, Colors.white);
  });
}

class _PendingAuthRepository extends InventarioRepository {
  _PendingAuthRepository()
    : super(
        SupabaseClient(
          'https://example.supabase.co',
          'test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  final _pending = Completer<AuthResponse>();
  int signInCalls = 0;

  @override
  Future<AuthResponse> signIn(String email, String password) {
    signInCalls++;
    return _pending.future;
  }
}
