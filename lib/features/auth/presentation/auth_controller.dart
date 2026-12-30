import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_bootstrap.dart';
import '../../../core/providers/shared_preferences_provider.dart';
import '../data/auth_messages.dart';
import '../data/auth_repository.dart';
import '../domain/auth_session_state.dart';
import '../domain/gym_membership.dart';
import '../domain/password_rules.dart';

part 'auth_controller.g.dart';

const String lastGymPreferenceKey = 'last_gym_id';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  if (!isSupabaseReady) {
    throw StateError('Supabase no esta inicializado.');
  }
  return AuthRepository(Supabase.instance.client);
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  StreamSubscription<AuthState>? _subscription;
  String? _loginPassword;

  @override
  AuthSessionState build() {
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
    });

    if (!isSupabaseReady) {
      return const AuthSessionState.signedOut();
    }

    final AuthRepository repository = ref.read(authRepositoryProvider);
    _subscription = repository.authChanges.listen(_onAuthEvent);
    Future<void>.microtask(_restoreSession);
    return const AuthSessionState.unknown();
  }

  Future<void> _restoreSession() async {
    if (!isSupabaseReady) {
      state = const AuthSessionState.signedOut();
      return;
    }
    final AuthRepository repository = ref.read(authRepositoryProvider);
    if (repository.currentSession == null) {
      state = const AuthSessionState.signedOut();
      return;
    }
    await _hydrateAuthenticated();
  }

  Future<void> _onAuthEvent(AuthState event) async {
    if (event.event == AuthChangeEvent.passwordRecovery) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        passwordRecovery: true,
        userId: event.session?.user.id,
        email: event.session?.user.email,
        clearMessages: true,
      );
      return;
    }
    if (event.session == null) {
      _loginPassword = null;
      state = const AuthSessionState.signedOut();
      return;
    }
    await _hydrateAuthenticated();
  }

  Future<void> _hydrateAuthenticated() async {
    final AuthRepository repository = ref.read(authRepositoryProvider);
    try {
      final List<GymMembership> memberships = await repository.fetchMemberships();
      final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
      final String? remembered = prefs.getString(lastGymPreferenceKey);
      final List<GymMembership> active = memberships
          .where((GymMembership item) => item.isActive)
          .toList();

      String? activeGymId;
      if (active.length == 1) {
        activeGymId = active.first.gymId;
      } else if (remembered != null &&
          active.any((GymMembership item) => item.gymId == remembered)) {
        activeGymId = remembered;
      }

      if (activeGymId != null) {
        await prefs.setString(lastGymPreferenceKey, activeGymId);
      }

      state = AuthSessionState(
        status: AuthStatus.authenticated,
        userId: repository.currentUser?.id,
        email: repository.currentUser?.email,
        mustChangePassword: repository.mustChangePassword,
        memberships: memberships,
        activeGymId: activeGymId,
        passwordRecovery: state.passwordRecovery,
      );
    } catch (error) {
      state = AuthSessionState.signedOut(errorMessage: friendlyAuthError(error));
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (!PasswordRules.isValidEmail(email) || password.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Revisa el correo y la contrasena.',
      );
      return;
    }
    if (!isSupabaseReady) {
      state = state.copyWith(
        errorMessage:
            'Falta configurar SUPABASE_URL y SUPABASE_ANON_KEY para entrar.',
      );
      return;
    }

    state = state.copyWith(isBusy: true, clearMessages: true);
    try {
      await ref.read(authRepositoryProvider).signIn(
        email: email,
        password: password,
      );
      _loginPassword = password;
      await _hydrateAuthenticated();
    } catch (error) {
      state = AuthSessionState.signedOut(
        errorMessage: friendlyAuthError(error),
      );
    }
  }

  Future<void> selectGym(String gymId) async {
    final bool allowed = state.activeMemberships.any(
      (GymMembership item) => item.gymId == gymId,
    );
    if (!allowed) {
      state = state.copyWith(errorMessage: 'No puedes entrar a ese gimnasio.');
      return;
    }
    await ref.read(sharedPreferencesProvider).setString(
      lastGymPreferenceKey,
      gymId,
    );
    state = state.copyWith(activeGymId: gymId, clearMessages: true);
  }

  Future<void> completeRequiredPasswordChange({
    required String newPassword,
    required String confirmation,
  }) async {
    if (newPassword != confirmation) {
      state = state.copyWith(errorMessage: 'Las contrasenas no coinciden.');
      return;
    }
    if (!PasswordRules.isReasonable(newPassword)) {
      state = state.copyWith(
        errorMessage:
            'Usa al menos 10 caracteres y mezcla letras, numeros o simbolos.',
      );
      return;
    }
    if (_loginPassword != null && newPassword == _loginPassword) {
      state = state.copyWith(
        errorMessage: 'No uses la contrasena inicial.',
      );
      return;
    }

    state = state.copyWith(isBusy: true, clearMessages: true);
    try {
      await ref.read(authRepositoryProvider).completePasswordChange(
        newPassword: newPassword,
        currentPassword: _loginPassword,
      );
      _loginPassword = null;
      await _hydrateAuthenticated();
    } catch (error) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: friendlyAuthError(error),
      );
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmation,
  }) async {
    if (newPassword != confirmation) {
      state = state.copyWith(errorMessage: 'Las contrasenas no coinciden.');
      return;
    }
    if (!PasswordRules.isReasonable(newPassword)) {
      state = state.copyWith(
        errorMessage:
            'Usa al menos 10 caracteres y mezcla letras, numeros o simbolos.',
      );
      return;
    }
    state = state.copyWith(isBusy: true, clearMessages: true);
    try {
      await ref.read(authRepositoryProvider).completePasswordChange(
        newPassword: newPassword,
        currentPassword: currentPassword,
      );
      state = state.copyWith(
        isBusy: false,
        infoMessage: 'Tu contrasena se actualizo.',
      );
    } catch (error) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: friendlyAuthError(error),
      );
    }
  }

  Future<void> sendPasswordReset(String email) async {
    if (!PasswordRules.isValidEmail(email)) {
      state = state.copyWith(errorMessage: 'Ingresa un correo valido.');
      return;
    }
    if (!isSupabaseReady) {
      state = state.copyWith(
        errorMessage:
            'Falta configurar SUPABASE_URL y SUPABASE_ANON_KEY para entrar.',
      );
      return;
    }
    state = state.copyWith(isBusy: true, clearMessages: true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      state = state.copyWith(
        isBusy: false,
        infoMessage:
            'Si el correo esta registrado, te enviamos un enlace para restablecerla.',
      );
    } catch (error) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: friendlyAuthError(error),
      );
    }
  }

  Future<void> finishPasswordRecovery(String newPassword) async {
    if (!PasswordRules.isReasonable(newPassword)) {
      state = state.copyWith(
        errorMessage:
            'Usa al menos 10 caracteres y mezcla letras, numeros o simbolos.',
      );
      return;
    }
    state = state.copyWith(isBusy: true, clearMessages: true);
    try {
      await ref.read(authRepositoryProvider).completePasswordChange(
        newPassword: newPassword,
      );
      state = state.copyWith(passwordRecovery: false);
      await _hydrateAuthenticated();
    } catch (error) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: friendlyAuthError(error),
      );
    }
  }

  Future<void> signOut() async {
    if (isSupabaseReady) {
      await ref.read(authRepositoryProvider).signOut();
    }
    _loginPassword = null;
    state = const AuthSessionState.signedOut();
  }
}
