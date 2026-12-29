class PickupEntity {
  final String id;
  final String userId;
  final String status;
  final DateTime? createdAt;
  final DateTime? requestedAt;
  final DateTime? completedAt;
  final int? pointsAwarded;
  final Map<String, dynamic>? rawData;

  const PickupEntity({
    required this.id,
    required this.userId,
    required this.status,
    this.createdAt,
    this.requestedAt,
    this.completedAt,
    this.pointsAwarded,
    this.rawData,
  });
}
