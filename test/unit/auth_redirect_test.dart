import 'package:espacio_fitness/features/auth/domain/auth_redirect.dart';
import 'package:espacio_fitness/features/auth/domain/auth_session_state.dart';
import 'package:espacio_fitness/features/auth/domain/gym_membership.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const GymMembership norteMember = GymMembership(
    gymId: 'gym-a',
    gymName: 'Espacio Norte',
    role: 'member',
    status: 'active',
  );
  const GymMembership surAdmin = GymMembership(
    gymId: 'gym-b',
    gymName: 'Espacio Sur',
    role: 'admin',
    status: 'active',
  );

  test('sin sesion redirige a login salvo rutas publicas', () {
    const AuthSessionState auth = AuthSessionState.signedOut();
    expect(
      resolveAuthRedirect(auth: auth, location: '/socio'),
      '/login',
    );
    expect(resolveAuthRedirect(auth: auth, location: '/login'), isNull);
    expect(resolveAuthRedirect(auth: auth, location: '/dev/design'), isNull);
  });

  test('must_change_password fuerza la pantalla de crear contrasena', () {
    const AuthSessionState auth = AuthSessionState(
      status: AuthStatus.authenticated,
      mustChangePassword: true,
      memberships: <GymMembership>[norteMember],
      activeGymId: 'gym-a',
    );
    expect(
      resolveAuthRedirect(auth: auth, location: '/socio'),
      '/crear-contrasena',
    );
    expect(
      resolveAuthRedirect(auth: auth, location: '/crear-contrasena'),
      isNull,
    );
  });

  test('sin gimnasio activo envia al selector', () {
    const AuthSessionState auth = AuthSessionState(
      status: AuthStatus.authenticated,
      memberships: <GymMembership>[norteMember, surAdmin],
    );
    expect(
      resolveAuthRedirect(auth: auth, location: '/socio'),
      '/elegir-gimnasio',
    );
  });

  test('admin y socio van a su panel', () {
    const AuthSessionState member = AuthSessionState(
      status: AuthStatus.authenticated,
      memberships: <GymMembership>[norteMember],
      activeGymId: 'gym-a',
    );
    const AuthSessionState admin = AuthSessionState(
      status: AuthStatus.authenticated,
      memberships: <GymMembership>[surAdmin],
      activeGymId: 'gym-b',
    );
    expect(resolveAuthRedirect(auth: member, location: '/login'), '/socio');
    expect(resolveAuthRedirect(auth: admin, location: '/login'), '/admin');
    expect(resolveAuthRedirect(auth: member, location: '/admin'), '/socio');
  });
}
