import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';

class PickupModel {
  final String id;
  final String userId;
  final String status;
  final DateTime? createdAt;
  final DateTime? requestedAt;
  final DateTime? completedAt;
  final int? pointsAwarded;
  final Map<String, dynamic> rawJson;

  const PickupModel({
    required this.id,
    required this.userId,
    required this.status,
    this.createdAt,
    this.requestedAt,
    this.completedAt,
    this.pointsAwarded,
    required this.rawJson,
  });

  factory PickupModel.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'];
    DateTime? createdAt;
    if (rawCreatedAt != null) {
      createdAt = DateTime.tryParse(rawCreatedAt.toString());
    }
    final rawRequestedAt = json['requested_at'];
    final requestedAt = rawRequestedAt == null
        ? null
        : DateTime.tryParse(rawRequestedAt.toString());
    final rawCompletedAt = json['completed_at'];
    final completedAt = rawCompletedAt == null
        ? null
        : DateTime.tryParse(rawCompletedAt.toString());
    final rawPointsAwarded = json['points_awarded'];
    final pointsAwarded = rawPointsAwarded is num
        ? rawPointsAwarded.toInt()
        : int.tryParse(rawPointsAwarded?.toString() ?? '');

    return PickupModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: createdAt,
      requestedAt: requestedAt,
      completedAt: completedAt,
      pointsAwarded: pointsAwarded,
      rawJson: json,
    );
  }

  PickupEntity toEntity() => PickupEntity(
    id: id,
    userId: userId,
    status: status,
    createdAt: createdAt,
    requestedAt: requestedAt,
    completedAt: completedAt,
    pointsAwarded: pointsAwarded,
    rawData: rawJson,
  );
}
