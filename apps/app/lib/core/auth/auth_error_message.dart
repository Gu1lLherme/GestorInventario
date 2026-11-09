import 'package:supabase_flutter/supabase_flutter.dart';

String authErrorMessage(AuthException error) {
  switch (error.code) {
    case 'email_not_confirmed':
      return 'Confirme seu e-mail antes de entrar.';
    case 'invalid_credentials':
      return 'E-mail ou senha incorretos.';
    case 'user_already_exists':
    case 'email_exists':
      return 'Este e-mail já possui uma conta. Use a opção de login.';
    case 'weak_password':
      return 'Escolha uma senha mais forte.';
    case 'over_email_send_rate_limit':
      return 'O limite de e-mails de confirmação foi atingido. Aguarde e tente novamente.';
    case 'over_request_rate_limit':
      return 'Muitas tentativas em pouco tempo. Aguarde alguns minutos.';
  }

  if (error.statusCode == '429') {
    return 'Muitas tentativas em pouco tempo. Aguarde alguns minutos.';
  }
  return 'Não foi possível acessar sua conta. Tente novamente.';
}
