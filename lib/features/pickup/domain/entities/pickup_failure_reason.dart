import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum PickupFailureReason {
  allowanceUsed,
  noActiveSubscription,
  addressMissing,
  planMisconfigured,
  sessionExpired,
  alreadyPending,
  unknown;

  String get localizedMessage => switch (this) {
    PickupFailureReason.allowanceUsed => LocaleKeys.pickup_allowance_used.tr(),
    PickupFailureReason.noActiveSubscription =>
      LocaleKeys.pickup_no_active_subscription.tr(),
    PickupFailureReason.addressMissing =>
      LocaleKeys.pickup_address_missing.tr(),
    PickupFailureReason.planMisconfigured =>
      LocaleKeys.pickup_plan_misconfigured.tr(),
    PickupFailureReason.sessionExpired =>
      LocaleKeys.pickup_session_expired.tr(),
    PickupFailureReason.alreadyPending =>
      LocaleKeys.pickup_already_pending.tr(),
    PickupFailureReason.unknown => LocaleKeys.pickup_could_not_request.tr(),
  };

  static PickupFailureReason fromException(Object error) {
    if (error is PostgrestException) {
      final code = error.code;
      final message = error.message;

      if (code == '23514') {
        return PickupFailureReason.allowanceUsed;
      }
      if (code == '28000') {
        return PickupFailureReason.sessionExpired;
      }
      if (code == '23505') {
        return PickupFailureReason.alreadyPending;
      }
      if (code == '22023') {
        if (message.contains('No active subscription')) {
          return PickupFailureReason.noActiveSubscription;
        }
        if (message.contains('Add your delivery address') ||
            message.contains('delivery address')) {
          return PickupFailureReason.addressMissing;
        }
        if (message.contains('weekly allowance')) {
          return PickupFailureReason.planMisconfigured;
        }
      }
    }

    final str = error.toString();
    if (str.contains('23514')) return PickupFailureReason.allowanceUsed;
    if (str.contains('28000')) return PickupFailureReason.sessionExpired;
    if (str.contains('23505')) return PickupFailureReason.alreadyPending;
    if (str.contains('No active subscription')) {
      return PickupFailureReason.noActiveSubscription;
    }
    if (str.contains('Add your delivery address') ||
        str.contains('delivery address')) {
      return PickupFailureReason.addressMissing;
    }
    if (str.contains('weekly allowance')) {
      return PickupFailureReason.planMisconfigured;
    }

    return PickupFailureReason.unknown;
  }
}
