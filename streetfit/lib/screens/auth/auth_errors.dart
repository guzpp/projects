import 'package:supabase_flutter/supabase_flutter.dart';

/// Превежда грешките от Supabase на български.
String authErrorToBg(AuthException e) {
  switch (e.code) {
    case 'invalid_credentials':
      return 'Грешен имейл или парола.';
    case 'user_already_exists':
      return 'Вече има акаунт с този имейл.';
    case 'email_not_confirmed':
      return 'Имейлът не е потвърден.';
    case 'weak_password':
      return 'Паролата е твърде слаба.';
    case 'otp_expired':
      return 'Кодът е невалиден или е изтекъл.';
    case 'over_email_send_rate_limit':
      return 'Твърде много заявки. Изчакай малко и опитай пак.';
    default:
      return e.message; // непознат код: показваме оригинала
  }
}