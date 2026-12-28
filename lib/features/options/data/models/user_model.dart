import 'package:bekia_pay/core/utils/extensions/json_parser_extension.dart';
import 'package:bekia_pay/features/options/domain/entities/user_entity.dart';

class UserModel {
  final String id;
  final String fullName;
  final String? email;
  final String? role;
  final int pointsBalance;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.pointsBalance,
    this.email,
    this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    const contextName = 'profiles';
    final points = json['points_balance'];
    if (points is! num || !points.isFinite || points < 0 || points % 1 != 0) {
      throw const FormatException(
        'profiles.points_balance must be a non-negative whole number',
      );
    }

    return UserModel(
      id: json.parseRequiredString('id', contextName: contextName),
      fullName: json.parseRequiredString('full_name', contextName: contextName),
      pointsBalance: points.toInt(),
      email: json.parseOptionalString('email', contextName: contextName),
      role: json.parseOptionalString('role', contextName: contextName),
    );
  }

  factory UserModel.fromEntity(UserEntity user) => UserModel(
    id: user.id,
    fullName: user.fullName,
    email: user.email,
    role: user.role,
    pointsBalance: user.pointsBalance,
  );

  UserEntity toEntity() => UserEntity(
    id: id,
    fullName: fullName,
    email: email,
    role: role,
    pointsBalance: pointsBalance,
  );

  /// The only column a client may still write on its own profile.
  Map<String, dynamic> toProfileUpdateJson() => {'full_name': fullName};
}
