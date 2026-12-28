import 'package:bekia_pay/features/options/domain/entities/customer_address_entity.dart';
import 'package:bekia_pay/features/options/domain/repos/options_repo.dart';

class GetCustomerAddressUseCase {
  final OptionsRepo _repository;

  const GetCustomerAddressUseCase(this._repository);

  Future<CustomerAddressEntity?> call() => _repository.getCustomerAddress();
}
