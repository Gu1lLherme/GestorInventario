import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/core/auth/auth_error_message.dart';
import 'package:frontend/core/forms/input_rules.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/widgets/adaptive_layout.dart';
import 'package:frontend/core/widgets/app_widgets.dart';
import 'package:frontend/repositories/inventario_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PortalScreen extends StatefulWidget {
  const PortalScreen({super.key});

  @override
  State<PortalScreen> createState() => _PortalScreenState();
}

class _PortalScreenState extends State<PortalScreen> {
  final _token = TextEditingController();

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (AppBreakpoints.isExpanded(constraints.maxWidth)) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: ResponsiveContent(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 48,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Center(child: _brandBlock(context, true)),
                      ),
                      const SizedBox(width: 72),
                      Expanded(
                        flex: 7,
                        child: FluidEntrance(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _managerCard(context),
                              const SizedBox(height: AppSpacing.lg),
                              _familyCard(context),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return ScreenBody(
            children: [
              const SizedBox(height: 8),
              _brandBlock(context, false),
              ResponsiveGrid(
                minItemWidth: 300,
                maxColumns: 2,
                children: [_managerCard(context), _familyCard(context)],
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _brandBlock(BuildContext context, bool expanded) => FluidEntrance(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        BrandLogo(size: expanded ? 152 : 104),
        const SizedBox(height: 24),
        Text(
          'Gestor de Inventário',
          textAlign: TextAlign.center,
          style: expanded
              ? Theme.of(context).textTheme.displayMedium
              : Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            'Transparência financeira e fiduciária na gestão da herança.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    ),
  );

  Widget _managerCard(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(LucideIcons.shield, color: AppColors.primary),
        const SizedBox(height: 14),
        Text(
          'Sou Inventariante',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        const Text(
          'Administre o espólio, declare ativos e preste contas com segurança.',
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: () => context.go('/auth'),
          icon: const Icon(LucideIcons.arrowRight),
          label: const Text('Criar ou acessar inventário'),
        ),
      ],
    ),
  );

  Widget _familyCard(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(LucideIcons.eye, color: AppColors.tertiary),
        const SizedBox(height: 14),
        Text(
          'Acesso da Família',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const StatusBadge(label: 'Somente leitura', status: AppStatus.success),
        const SizedBox(height: 8),
        const Text(
          'Use o token compartilhado pelo inventariante para auditar o patrimônio.',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _token,
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'\s')),
            LengthLimitingTextInputFormatter(64),
          ],
          decoration: const InputDecoration(
            labelText: 'Token de auditoria',
            prefixIcon: Icon(LucideIcons.keyRound),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            final token = _token.text.trim();
            final error = AppValidators.auditToken(token);
            if (error != null) {
              return showMessage(context, error);
            }
            context.go('/auditoria?token=${Uri.encodeQueryComponent(token)}');
          },
          icon: const Icon(LucideIcons.unlock),
          label: const Text('Visualizar patrimônio'),
        ),
      ],
    ),
  );
}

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
