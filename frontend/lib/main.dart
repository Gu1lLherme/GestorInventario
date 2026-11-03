import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:frontend/core/config/app_config.dart';
import 'package:frontend/core/router/app_router.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/repositories/inventario_repository.dart';
import 'package:go_router/go_router.dart';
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
    authOptions: const FlutterAuthClientOptions(
      autoRefreshToken: true,
      persistSession: true,
    ),
  );
  final repository = InventarioRepository(Supabase.instance.client);
  runApp(GestorInventarioApp(repository: repository));
}

class GestorInventarioApp extends StatefulWidget {
  const GestorInventarioApp({super.key, required this.repository});

  final InventarioRepository repository;

  @override
  State<GestorInventarioApp> createState() => _GestorInventarioAppState();
}

class _GestorInventarioAppState extends State<GestorInventarioApp> {
  late final AuthRouterRefresh _authRefresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authRefresh = AuthRouterRefresh(widget.repository.authChanges);
    _router = createRouter(widget.repository, refreshListenable: _authRefresh);
  }

  @override
  void dispose() {
    _router.dispose();
    _authRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Gestor de Inventário',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: _router,
    builder: (context, child) => ColoredBox(
      color: AppColors.background,
      child: child ?? const SizedBox.shrink(),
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
