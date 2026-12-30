import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/gym_membership.dart';

class CreatedMemberResult {
  const CreatedMemberResult({
    required this.alreadyExisted,
    required this.message,
    this.initialPassword,
  });

  final bool alreadyExisted;
  final String message;
  final String? initialPassword;
}

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authChanges => _client.auth.onAuthStateChange;

  bool get mustChangePassword {
    final Object? flag = currentUser?.appMetadata['must_change_password'];
    return flag == true;
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> sendPasswordReset(String email) {
    return _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> refreshSession() async {
    await _client.auth.refreshSession();
  }

  Future<List<GymMembership>> fetchMemberships() async {
    final String? userId = currentUser?.id;
    if (userId == null) {
      return const <GymMembership>[];
    }

    final List<dynamic> rows = await _client
        .from('memberships')
        .select('gym_id, role, status, gyms(name)')
        .eq('user_id', userId);

    return rows.map((dynamic row) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
      final Object? gym = map['gyms'];
      String gymName = '';
      if (gym is Map) {
        gymName = gym['name'] as String? ?? '';
      }
      return GymMembership(
        gymId: map['gym_id'] as String,
        gymName: gymName,
        role: map['role'] as String,
        status: map['status'] as String,
      );
    }).toList();
  }

  Future<void> completePasswordChange({
    required String newPassword,
    String? currentPassword,
  }) async {
    final FunctionResponse response = await _invoke(
      'complete-password-change',
      <String, dynamic>{
        'new_password': newPassword,
        'current_password': ?currentPassword,
      },
    );
    _throwIfFunctionFailed(response);
    await refreshSession();
  }

  Future<CreatedMemberResult> createMember({
    required String gymId,
    required String email,
    required String displayName,
    String? initialPassword,
  }) async {
    final FunctionResponse response = await _invoke(
      'admin-create-member',
      <String, dynamic>{
        'gym_id': gymId,
        'email': email.trim(),
        'display_name': displayName.trim(),
        if (initialPassword != null && initialPassword.isNotEmpty)
          'initial_password': initialPassword,
      },
    );
    _throwIfFunctionFailed(response);
    final Map<String, dynamic> data = Map<String, dynamic>.from(
      response.data as Map,
    );
    return CreatedMemberResult(
      alreadyExisted: data['already_existed'] == true,
      message: data['message'] as String? ?? '',
      initialPassword: data['initial_password'] as String?,
    );
  }

  Future<List<Map<String, dynamic>>> listGymMembers(String gymId) async {
    final dynamic rows = await _client.rpc(
      'admin_gym_member_emails',
      params: <String, dynamic>{'p_gym_id': gymId},
    );
    return (rows as List<dynamic>)
        .map((dynamic row) => Map<String, dynamic>.from(row as Map))
        .toList();
  }

  Future<Map<String, dynamic>> resetMemberPassword({
    required String gymId,
    required String userId,
  }) async {
    final FunctionResponse response = await _invoke(
      'admin-reset-member-password',
      <String, dynamic>{'gym_id': gymId, 'user_id': userId},
    );
    _throwIfFunctionFailed(response);
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<FunctionResponse> _invoke(
    String name,
    Map<String, dynamic> body,
  ) async {
    try {
      return await _client.functions.invoke(name, body: body);
    } on FunctionException catch (error) {
      final Object? details = error.details;
      if (details is Map && details['error'] is String) {
        throw AuthException(details['error'] as String);
      }
      throw const AuthException('No se pudo completar la accion.');
    }
  }

  void _throwIfFunctionFailed(FunctionResponse response) {
    if (response.status >= 400) {
      final Object? data = response.data;
      if (data is Map && data['error'] is String) {
        throw AuthException(data['error'] as String);
      }
      throw const AuthException('No se pudo completar la accion.');
    }
  }
}
