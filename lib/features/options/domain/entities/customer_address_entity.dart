class CustomerAddressEntity {
  final String phone;
  final String governorate;
  final String city;
  final String street;
  final String houseNumber;
  final String floor;
  final String? apartmentNumber;

  const CustomerAddressEntity({
    required this.phone,
    required this.governorate,
    required this.city,
    required this.street,
    required this.houseNumber,
    required this.floor,
    this.apartmentNumber,
  });

  /// The same rule the database enforces: a row only exists when every one of
  /// these is filled, because the collector has to be able to get there.
  bool get isComplete {
    bool filled(String? value) => value != null && value.trim().isNotEmpty;
    return filled(phone) &&
        filled(governorate) &&
        filled(city) &&
        filled(street) &&
        filled(houseNumber) &&
        filled(floor);
  }
}
