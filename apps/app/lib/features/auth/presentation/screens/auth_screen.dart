import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gestor_inventario_app/core/auth/auth_error_message.dart';
import 'package:gestor_inventario_app/core/forms/input_rules.dart';
import 'package:gestor_inventario_app/core/theme/app_theme.dart';
import 'package:gestor_inventario_app/core/widgets/adaptive_layout.dart';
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
      if (mounted) context.go('/inventarios');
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
                              'Comece com as informações que você já tem',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Registre os dados do falecido, inclua a família e cadastre os bens conhecidos. O restante pode ser preenchido depois.',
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
            _signUp ? 'Crie sua conta' : 'Acesse sua conta',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            _signUp
                ? 'Use seu e-mail para salvar o preenchimento e continuar quando precisar.'
                : 'Continue o inventário do ponto em que parou.',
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                  errorMaxLines: 3,
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Mostrar senha' : 'Ocultar senha',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff),
                  ),
                ),
                validator: AppValidators.password,
              ),
              if (_signUp) ...[
                const SizedBox(height: AppSpacing.sm),
                _PasswordRequirements(controller: _password),
              ],
            ],
          ),
          MotionSurface(
            borderRadius: AppRadius.control,
            enabled: !_busy,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AppMotion.fast,
                  child: _busy
                      ? Semantics(
                          key: ValueKey('auth-loading'),
                          label: 'Autenticando',
                          child: const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          _signUp ? 'Criar conta e continuar' : 'Entrar',
                          key: ValueKey('auth-label'),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PasswordRequirements extends StatelessWidget {
  const _PasswordRequirements({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final password = value.text;
          final requirements = <(String, bool)>[
            ('8 ou mais caracteres', password.length >= 8),
            ('Uma letra maiúscula', RegExp(r'[A-Z]').hasMatch(password)),
            ('Uma letra minúscula', RegExp(r'[a-z]').hasMatch(password)),
            (
              'Um caractere especial',
              RegExp(r'[^A-Za-z0-9\s]').hasMatch(password),
            ),
          ];
          return Semantics(
            container: true,
            label: 'Requisitos da senha',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A senha deve conter:',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xs),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = AppSpacing.sm;
                    final columns = constraints.maxWidth >= 340 ? 2 : 1;
                    final itemWidth = columns == 2
                        ? (constraints.maxWidth - spacing) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final requirement in requirements)
                          SizedBox(
                            width: itemWidth,
                            child: _PasswordRequirement(
                              label: requirement.$1,
                              met: requirement.$2,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
}

class _PasswordRequirement extends StatelessWidget {
  const _PasswordRequirement({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final color = met ? AppColors.secondary : AppColors.muted;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: '$label: ${met ? 'atendido' : 'pendente'}',
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : AppMotion.fast,
            child: Icon(
              met ? LucideIcons.checkCircle2 : LucideIcons.circle,
              key: ValueKey(met),
              size: 17,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: reduceMotion ? Duration.zero : AppMotion.fast,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: color,
                fontWeight: met ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(label),
            ),
          ),
        ],
      ),
    );
  }
}
