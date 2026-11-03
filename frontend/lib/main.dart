import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:frontend/core/config/app_config.dart';
import 'package:frontend/core/router/app_router.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/repositories/inventario_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  if (!AppConfig.isConfigured) {
    runApp(const ConfigurationRequiredApp());
    return;
  }
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseKey,
  );
  final repository = InventarioRepository(Supabase.instance.client);
  runApp(GestorInventarioApp(repository: repository));
}

class GestorInventarioApp extends StatelessWidget {
  GestorInventarioApp({super.key, required InventarioRepository repository})
    : _router = createRouter(repository);

  final RouterConfig<Object> _router;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Gestor de Inventário',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: _router,
    builder: (context, child) => LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 640;
        return ColoredBox(
          color: isWide ? AppColors.surfaceContainer : AppColors.background,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  border: isWide
                      ? const Border.symmetric(
                          vertical: BorderSide(color: AppColors.border),
                        )
                      : null,
                  boxShadow: isWide ? AppShadows.card : null,
                ),
                child: ClipRect(child: child ?? const SizedBox.shrink()),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class ConfigurationRequiredApp extends StatelessWidget {
  const ConfigurationRequiredApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: const Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.key_off_outlined,
                  size: 48,
                  color: AppColors.tertiary,
                ),
                SizedBox(height: 16),
                Text(
                  'Configure o Supabase',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 10),
                Text(
                  'Execute com --dart-define=SUPABASE_URL=... e '
                  '--dart-define=SUPABASE_ANON_KEY=... . Nenhuma credencial foi encontrada no ambiente.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
