class GymMembership {
  const GymMembership({
    required this.gymId,
    required this.gymName,
    required this.role,
    required this.status,
  });

  final String gymId;
  final String gymName;
  final String role;
  final String status;

  bool get isAdmin => role == 'admin';
  bool get isActive => status == 'active';
}
