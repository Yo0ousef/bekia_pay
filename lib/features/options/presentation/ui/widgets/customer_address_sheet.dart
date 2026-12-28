import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/shared/logic/validators.dart';
import 'package:bekia_pay/core/shared/widgets/custom_button.dart';
import 'package:bekia_pay/core/shared/widgets/custom_text_form_field.dart';
import 'package:bekia_pay/core/shared/widgets/phone_field.dart';
import 'package:bekia_pay/core/utils/constants/app_constants.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/show_toast_snack_bar.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/options/presentation/logic/customer_address_cubit/customer_address_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Pops with `true` once the address is saved.
class CustomerAddressSheet extends StatelessWidget {
  const CustomerAddressSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerAddressCubit, CustomerAddressState>(
      listener: (context, state) {
        if (state.status == CustomerAddressStatus.saved) {
          Navigator.of(context).pop(true);
        } else if (state.status == CustomerAddressStatus.failure) {
          showToastSnackBar(
            context,
            message: state.message ?? LocaleKeys.something_went_wrong.tr(),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<CustomerAddressCubit>();
        if (state.status == CustomerAddressStatus.loading) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: AppConstants.loading),
          );
        }
        final isSaving = state.status == CustomerAddressStatus.saving;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.delivery_details.tr(),
                  style: ThemingTypography.styleBold20(context),
                ),
                8.vGap,
                Text(
                  LocaleKeys.delivery_details_description.tr(),
                  style: ThemingTypography.styleRegular14(context),
                ),
                20.vGap,
                Form(
                  key: cubit.formKey,
                  child: Column(
                    children: [
                      PhoneField(
                        initialPhone: state.phone.isEmpty ? null : state.phone,
                        onChanged: cubit.onPhoneNumberChanged,
                        labelText: LocaleKeys.phone_number.tr(),
                        labelStyle: ThemingTypography.styleRegular20(context),
                      ),
                      10.vGap,
                      CustomTextFormField(
                        labelText: LocaleKeys.governorate.tr(),
                        controller: cubit.governorateController,
                        keyboardType: TextInputType.text,
                        validator: Validators.emptyValidate,
                      ),
                      10.vGap,
                      CustomTextFormField(
                        labelText: LocaleKeys.city.tr(),
                        controller: cubit.cityController,
                        keyboardType: TextInputType.text,
                        validator: Validators.emptyValidate,
                      ),
                      10.vGap,
                      CustomTextFormField(
                        labelText: LocaleKeys.street.tr(),
                        controller: cubit.streetController,
                        keyboardType: TextInputType.text,
                        validator: Validators.emptyValidate,
                      ),
                      10.vGap,
                      CustomTextFormField(
                        labelText: LocaleKeys.house_number.tr(),
                        controller: cubit.houseNumberController,
                        keyboardType: TextInputType.text,
                        validator: Validators.emptyValidate,
                      ),
                      10.vGap,
                      CustomTextFormField(
                        labelText: LocaleKeys.floor.tr(),
                        controller: cubit.floorController,
                        keyboardType: TextInputType.number,
                        validator: Validators.numbersValidate,
                      ),
                      10.vGap,
                      CustomTextFormField(
                        labelText: LocaleKeys.apartment_number.tr(),
                        controller: cubit.apartmentNumberController,
                        keyboardType: TextInputType.number,
                        // Optional: a house has no apartment number.
                        validator: (_) => null,
                      ),
                    ],
                  ),
                ),
                24.vGap,
                CustomButton(
                  onPressed: isSaving ? null : cubit.save,
                  text: LocaleKeys.save_and_continue.tr(),
                  width: double.infinity,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
