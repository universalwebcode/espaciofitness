import 'gym_membership.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthSessionState {
  const AuthSessionState({
    required this.status,
    this.userId,
    this.email,
    this.mustChangePassword = false,
    this.memberships = const <GymMembership>[],
    this.activeGymId,
    this.isBusy = false,
    this.errorMessage,
    this.infoMessage,
    this.passwordRecovery = false,
  });

  const AuthSessionState.unknown() : this(status: AuthStatus.unknown);

  const AuthSessionState.signedOut({String? errorMessage})
    : this(status: AuthStatus.unauthenticated, errorMessage: errorMessage);

  final AuthStatus status;
  final String? userId;
  final String? email;
  final bool mustChangePassword;
  final List<GymMembership> memberships;
  final String? activeGymId;
  final bool isBusy;
  final String? errorMessage;
  final String? infoMessage;
  final bool passwordRecovery;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  List<GymMembership> get activeMemberships =>
      memberships.where((GymMembership item) => item.isActive).toList();

  GymMembership? get activeMembership {
    if (activeGymId == null) {
      return null;
    }
    for (final GymMembership item in activeMemberships) {
      if (item.gymId == activeGymId) {
        return item;
      }
    }
    return null;
  }

  bool get needsGymSelection =>
      isAuthenticated &&
      !mustChangePassword &&
      !passwordRecovery &&
      activeMembership == null;

  AuthSessionState copyWith({
    AuthStatus? status,
    String? userId,
    String? email,
    bool? mustChangePassword,
    List<GymMembership>? memberships,
    String? activeGymId,
    bool clearActiveGym = false,
    bool? isBusy,
    String? errorMessage,
    String? infoMessage,
    bool clearMessages = false,
    bool? passwordRecovery,
  }) {
    return AuthSessionState(
      status: status ?? this.status,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      memberships: memberships ?? this.memberships,
      activeGymId: clearActiveGym ? null : (activeGymId ?? this.activeGymId),
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearMessages ? null : (infoMessage ?? this.infoMessage),
      passwordRecovery: passwordRecovery ?? this.passwordRecovery,
    );
  }
}
