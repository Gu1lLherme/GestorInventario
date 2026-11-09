import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/auth/auth_error_message.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/app_widgets.dart';
import 'package:gestor_inventario_app/features/inventory/data/inventario_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.repository});
  final InventarioRepository repository;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    try {
      final AuthResponse response;
      if (_signUp) {
        response = await widget.repository.signUp(
          InputSanitizers.email(_email.text),
          _password.text,
          _name.text.trim(),
        );
      } else {
        response = await widget.repository.signIn(
          InputSanitizers.email(_email.text),
          _password.text,
        );
      }
      if (response.session == null) {
        if (mounted) {
          setState(() => _signUp = false);
          showMessage(
            context,
            'Verifique seu e-mail para continuar. Se a conta já existir, use a opção de login.',
          );
        }
        return;
      }
      TextInput.finishAutofillContext();
      if (mounted) context.go('/meus-inventarios');
    } on AuthException catch (error) {
      if (mounted) showMessage(context, authErrorMessage(error));
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Não foi possível acessar sua conta. Verifique sua conexão.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (AppBreakpoints.isExpanded(constraints.maxWidth)) {
            return Row(
              children: [
                Expanded(
                  child: ColoredBox(
                    color: AppColors.neutral,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const BrandLogo(size: 144),
                            const SizedBox(height: 28),
                            Text(
                              'Organização com serenidade.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Um ambiente seguro para administrar o patrimônio e prestar contas à família.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(child: _authForm()),
              ],
            );
          }
          return _authForm();
        },
      ),
    ),
  );

  Widget _authForm() => AutofillGroup(
    child: Form(
      key: _formKey,
      child: ScreenBody(
        maxWidth: 560,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.go('/login'),
              icon: const Icon(LucideIcons.arrowLeft),
              label: const Text('Voltar ao início'),
            ),
          ),
          const Center(child: BrandLogo(size: 88)),
          Text(
            'Acesse ou crie sua conta',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const Text(
            'Organize e acompanhe o patrimônio da família com transparência.',
          ),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Criar conta')),
              ButtonSegment(value: false, label: Text('Já tenho login')),
            ],
            selected: {_signUp},
            onSelectionChanged: (value) =>
                setState(() => _signUp = value.first),
          ),
          if (_signUp)
            TextFormField(
              controller: _name,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [LengthLimitingTextInputFormatter(120)],
              decoration: const InputDecoration(labelText: 'Nome completo'),
              validator: AppValidators.name,
            ),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            textInputAction: TextInputAction.next,
            autocorrect: false,
            inputFormatters: [LengthLimitingTextInputFormatter(254)],
            decoration: const InputDecoration(labelText: 'Seu melhor e-mail'),
            validator: AppValidators.email,
          ),
          TextFormField(
            controller: _password,
            obscureText: _obscure,
            autofillHints: [
              _signUp ? AutofillHints.newPassword : AutofillHints.password,
            ],
            textInputAction: TextInputAction.done,
            inputFormatters: [LengthLimitingTextInputFormatter(128)],
            onFieldSubmitted: (_) => _busy ? null : _submit(),
            decoration: InputDecoration(
              labelText: 'Senha segura',
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff),
              ),
            ),
            validator: AppValidators.password,
          ),
          ElevatedButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Continuar para o inventário'),
          ),
        ],
      ),
    ),
  );
}
