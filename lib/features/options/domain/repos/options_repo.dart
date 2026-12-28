import 'package:bekia_pay/features/options/domain/entities/customer_address_entity.dart';
import 'package:bekia_pay/features/options/domain/entities/user_entity.dart';

abstract class OptionsRepo {
  Future<UserEntity> getUserProfile();

  Future<void> updateUserProfile(UserEntity user);

  /// Null when the customer has not given an address yet.
  Future<CustomerAddressEntity?> getCustomerAddress();

  Future<void> saveCustomerAddress(CustomerAddressEntity address);

  Future<void> signOut();
}
