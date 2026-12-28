class UserEntity {
  final String id;
  final String fullName;
  final String? email;
  final String? role;
  final int pointsBalance;

  const UserEntity({
    required this.id,
    required this.fullName,
    required this.pointsBalance,
    this.email,
    this.role,
  });
}
