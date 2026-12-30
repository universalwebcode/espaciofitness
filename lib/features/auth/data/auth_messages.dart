import 'package:supabase_flutter/supabase_flutter.dart';

String friendlyAuthError(Object error) {
  if (error is AuthException) {
    final String message = error.message.toLowerCase();
    if (message.contains('invalid login') ||
        message.contains('invalid credentials') ||
        message.contains('invalid_grant')) {
      return 'Correo o contrasena incorrectos.';
    }
    if (message.contains('network') || message.contains('failed host')) {
      return 'No hay conexion. Revisa tu red e intentalo de nuevo.';
    }
    return error.message;
  }
  return 'No pudimos completar la accion. Intentalo de nuevo.';
}
