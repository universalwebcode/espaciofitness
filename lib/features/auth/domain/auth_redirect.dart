import 'auth_session_state.dart';

/// Guardas de navegacion. Funcion pura para poder probarla sin widgets.
String? resolveAuthRedirect({
  required AuthSessionState auth,
  required String location,
}) {
  const Set<String> publicRoutes = <String>{
    '/login',
    '/olvide-contrasena',
    '/dev/design',
  };

  if (auth.status == AuthStatus.unknown) {
    return location == '/cargando' ? null : '/cargando';
  }

  if (auth.passwordRecovery) {
    return location == '/restablecer-contrasena'
        ? null
        : '/restablecer-contrasena';
  }

  if (!auth.isAuthenticated) {
    return publicRoutes.contains(location) ? null : '/login';
  }

  if (auth.mustChangePassword) {
    return location == '/crear-contrasena' ? null : '/crear-contrasena';
  }

  if (auth.needsGymSelection) {
    return location == '/elegir-gimnasio' ? null : '/elegir-gimnasio';
  }

  final bool isAdmin = auth.activeMembership?.isAdmin ?? false;
  final String home = isAdmin ? '/admin' : '/socio';

  if (location == '/login' ||
      location == '/cargando' ||
      location == '/crear-contrasena' ||
      location == '/elegir-gimnasio' ||
      location == '/olvide-contrasena' ||
      location == '/restablecer-contrasena' ||
      location == '/') {
    return home;
  }

  if (location.startsWith('/admin') && !isAdmin) {
    return '/socio';
  }
  if (location.startsWith('/socio') && isAdmin) {
    return '/admin';
  }

  return null;
}
