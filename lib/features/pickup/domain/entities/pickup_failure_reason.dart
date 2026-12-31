import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum PickupFailureReason {
  allowanceUsed,
  freeAllowanceUsed,
  noActiveSubscription,
  addressMissing,
  planMisconfigured,
  sessionExpired,
  alreadyPending,
  unknown;

  String get localizedMessage => switch (this) {
    PickupFailureReason.allowanceUsed => LocaleKeys.pickup_allowance_used.tr(),
    PickupFailureReason.freeAllowanceUsed =>
      LocaleKeys.pickup_free_allowance_used.tr(),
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
    final message = error is PostgrestException ? error.message : error.toString();
    final code = error is PostgrestException ? error.code : null;

    if (message.contains('Free pickup')) {
      return PickupFailureReason.freeAllowanceUsed;
    }
    if (message.contains('Weekly allowance')) {
      return PickupFailureReason.allowanceUsed;
    }

    if (code == '23514' || error.toString().contains('23514')) {
      return PickupFailureReason.allowanceUsed;
    }
    if (code == '28000' || error.toString().contains('28000')) {
      return PickupFailureReason.sessionExpired;
    }
    if (code == '23505' || error.toString().contains('23505')) {
      return PickupFailureReason.alreadyPending;
    }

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

    return PickupFailureReason.unknown;
  }
}
