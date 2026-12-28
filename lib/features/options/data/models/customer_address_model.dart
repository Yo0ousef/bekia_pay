import 'package:bekia_pay/core/utils/extensions/json_parser_extension.dart';
import 'package:bekia_pay/features/options/domain/entities/customer_address_entity.dart';

class CustomerAddressModel {
  final String phone;
  final String governorate;
  final String city;
  final String street;
  final String houseNumber;
  final String floor;
  final String? apartmentNumber;

  const CustomerAddressModel({
    required this.phone,
    required this.governorate,
    required this.city,
    required this.street,
    required this.houseNumber,
    required this.floor,
    this.apartmentNumber,
  });

  factory CustomerAddressModel.fromJson(Map<String, dynamic> json) {
    const contextName = 'customer_addresses';
    return CustomerAddressModel(
      phone: json.parseRequiredString('phone', contextName: contextName),
      governorate: json.parseRequiredString(
        'governorate',
        contextName: contextName,
      ),
      city: json.parseRequiredString('city', contextName: contextName),
      street: json.parseRequiredString('street', contextName: contextName),
      houseNumber: json.parseRequiredString(
        'house_number',
        contextName: contextName,
      ),
      floor: json.parseRequiredString('floor', contextName: contextName),
      apartmentNumber: json.parseOptionalString(
        'apartment_number',
        contextName: contextName,
      ),
    );
  }

  factory CustomerAddressModel.fromEntity(CustomerAddressEntity address) =>
      CustomerAddressModel(
        phone: address.phone,
        governorate: address.governorate,
        city: address.city,
        street: address.street,
        houseNumber: address.houseNumber,
        floor: address.floor,
        apartmentNumber: address.apartmentNumber,
      );

  CustomerAddressEntity toEntity() => CustomerAddressEntity(
    phone: phone,
    governorate: governorate,
    city: city,
    street: street,
    houseNumber: houseNumber,
    floor: floor,
    apartmentNumber: apartmentNumber,
  );

  Map<String, dynamic> toJson({required String userId}) => {
    'user_id': userId,
    'phone': phone,
    'governorate': governorate,
    'city': city,
    'street': street,
    'house_number': houseNumber,
    'floor': floor,
    'apartment_number': apartmentNumber,
  };
}
