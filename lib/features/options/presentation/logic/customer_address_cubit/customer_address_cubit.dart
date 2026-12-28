import 'dart:async';

import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/auth/domain/errors/auth_failure.dart';
import 'package:bekia_pay/features/options/domain/entities/customer_address_entity.dart';
import 'package:bekia_pay/features/options/domain/use_cases/get_customer_address_use_case.dart';
import 'package:bekia_pay/features/options/domain/use_cases/save_customer_address_use_case.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum CustomerAddressStatus { loading, ready, saving, saved, failure }

class CustomerAddressState {
  final CustomerAddressStatus status;
  final String? message;
  final String phone;

  const CustomerAddressState._(this.status, {this.message, this.phone = ''});

  const CustomerAddressState.loading()
    : this._(CustomerAddressStatus.loading);

  const CustomerAddressState.ready(String phone)
    : this._(CustomerAddressStatus.ready, phone: phone);

  const CustomerAddressState.saving()
    : this._(CustomerAddressStatus.saving);

  const CustomerAddressState.saved() : this._(CustomerAddressStatus.saved);

  const CustomerAddressState.failure(String message)
    : this._(CustomerAddressStatus.failure, message: message);
}

/// Loads the customer's phone + address, then writes them back.
class CustomerAddressCubit extends Cubit<CustomerAddressState> {
  CustomerAddressCubit({
    required GetCustomerAddressUseCase getAddress,
    required SaveCustomerAddressUseCase saveAddress,
  }) : _getAddress = getAddress,
       _saveAddress = saveAddress,
       super(const CustomerAddressState.loading()) {
    _load();
  }

  final GetCustomerAddressUseCase _getAddress;
  final SaveCustomerAddressUseCase _saveAddress;

  final formKey = GlobalKey<FormState>();
  final governorateController = TextEditingController();
  final cityController = TextEditingController();
  final streetController = TextEditingController();
  final houseNumberController = TextEditingController();
  final floorController = TextEditingController();
  final apartmentNumberController = TextEditingController();

  String _phone = '';

  Future<void> _load() async {
    try {
      final address = await _getAddress();
      if (address != null) {
        _phone = address.phone;
        governorateController.text = address.governorate;
        cityController.text = address.city;
        streetController.text = address.street;
        houseNumberController.text = address.houseNumber;
        floorController.text = address.floor;
        apartmentNumberController.text = address.apartmentNumber ?? '';
      }
      if (!isClosed) emit(CustomerAddressState.ready(_phone));
    } on AuthFailure catch (failure) {
      if (!isClosed) emit(CustomerAddressState.failure(failure.message));
    } on TimeoutException {
      if (!isClosed) {
        emit(CustomerAddressState.failure(LocaleKeys.request_timed_out.tr()));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          CustomerAddressState.failure(LocaleKeys.something_went_wrong.tr()),
        );
      }
    }
  }

  void onPhoneNumberChanged(String value) => _phone = value;

  Future<bool> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;

    final apartment = apartmentNumberController.text.trim();
    emit(const CustomerAddressState.saving());
    try {
      await _saveAddress(
        CustomerAddressEntity(
          phone: _phone.trim(),
          governorate: governorateController.text.trim(),
          city: cityController.text.trim(),
          street: streetController.text.trim(),
          houseNumber: houseNumberController.text.trim(),
          floor: floorController.text.trim(),
          apartmentNumber: apartment.isEmpty ? null : apartment,
        ),
      );
      if (!isClosed) emit(const CustomerAddressState.saved());
      return true;
    } on AuthFailure catch (failure) {
      if (!isClosed) emit(CustomerAddressState.failure(failure.message));
    } on TimeoutException {
      if (!isClosed) {
        emit(CustomerAddressState.failure(LocaleKeys.request_timed_out.tr()));
      }
    } catch (error) {
      // 23505 on customer_addresses_phone_key: another account has this number.
      final message = error.toString().contains('23505')
          ? LocaleKeys.phone_already_used.tr()
          : LocaleKeys.something_went_wrong.tr();
      if (!isClosed) emit(CustomerAddressState.failure(message));
    }
    return false;
  }

  @override
  Future<void> close() {
    for (final controller in [
      governorateController,
      cityController,
      streetController,
      houseNumberController,
      floorController,
      apartmentNumberController,
    ]) {
      controller.dispose();
    }
    return super.close();
  }
}
