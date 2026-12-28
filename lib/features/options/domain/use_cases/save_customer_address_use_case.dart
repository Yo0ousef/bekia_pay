import 'package:bekia_pay/features/options/domain/entities/customer_address_entity.dart';
import 'package:bekia_pay/features/options/domain/repos/options_repo.dart';

class SaveCustomerAddressUseCase {
  final OptionsRepo _repository;

  const SaveCustomerAddressUseCase(this._repository);

  Future<void> call(CustomerAddressEntity address) =>
      _repository.saveCustomerAddress(address);
}
