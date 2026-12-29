import 'package:supabase_flutter/supabase_flutter.dart';

enum PickupFailureReason {
  allowanceUsed,
  noActiveSubscription,
  addressMissing,
  planMisconfigured,
  sessionExpired,
  alreadyPending,
  unknown;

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
