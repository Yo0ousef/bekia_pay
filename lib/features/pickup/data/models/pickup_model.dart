import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';

class PickupModel {
  final String id;
  final String userId;
  final String status;
  final DateTime? createdAt;
  final Map<String, dynamic> rawJson;

  const PickupModel({
    required this.id,
    required this.userId,
    required this.status,
    this.createdAt,
    required this.rawJson,
  });

  factory PickupModel.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'];
    DateTime? createdAt;
    if (rawCreatedAt != null) {
      createdAt = DateTime.tryParse(rawCreatedAt.toString());
    }

    return PickupModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: createdAt,
      rawJson: json,
    );
  }

  PickupEntity toEntity() => PickupEntity(
    id: id,
    userId: userId,
    status: status,
    createdAt: createdAt,
    rawData: rawJson,
  );
}
