import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:easy_localization/easy_localization.dart';

class Validators {
  Validators._();

  static String? emptyValidate(String? value) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.required.tr();
    }
    return null;
  }

  static String? numbersValidate(String? value) {
    final RegExp numberRegex = RegExp(r'^[0-9]+$');
    if (value == null || value.isEmpty) {
      return LocaleKeys.required.tr();
    }
    if (!numberRegex.hasMatch(value)) {
      return LocaleKeys.please_enter_valid_number.tr();
    }
    return null;
  }
}
