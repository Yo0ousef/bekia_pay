import 'package:bekia_pay/features/options/domain/entities/service_area_entity.dart';

class ServiceAreaModel {
  final String id;
  final String governorate;
  final String area;
  final bool isActive;

  const ServiceAreaModel({
    required this.id,
    required this.governorate,
    required this.area,
    required this.isActive,
  });

  factory ServiceAreaModel.fromJson(Map<String, dynamic> json) {
    return ServiceAreaModel(
      id: json['id']?.toString() ?? '',
      governorate: json['governorate']?.toString() ?? '',
      area: json['area']?.toString() ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  ServiceAreaEntity toEntity() => ServiceAreaEntity(
    id: id,
    governorate: governorate,
    area: area,
    isActive: isActive,
  );
}
