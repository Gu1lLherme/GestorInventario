import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:gestor_inventario_app/app/gestor_inventario_app.dart';
import 'package:gestor_inventario_app/core/config/app_config.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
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
