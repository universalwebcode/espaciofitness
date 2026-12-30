import 'package:espacio_fitness/features/auth/domain/auth_session_state.dart';
import 'package:espacio_fitness/features/auth/presentation/auth_controller.dart';

class StubAuthController extends AuthController {
  StubAuthController(this.initial);

  final AuthSessionState initial;

  @override
  AuthSessionState build() => initial;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AuthSessionState.signedOut(
      errorMessage: 'Correo o contrasena incorrectos.',
    );
  }

  @override
  Future<void> selectGym(String gymId) async {
    state = state.copyWith(activeGymId: gymId);
  }
}
