import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/show_toast_snack_bar.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/options/presentation/ui/widgets/customer_address_gate.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class RequestPickupButton extends StatelessWidget {
  const RequestPickupButton({
    super.key,
    this.color = AppColors.primaryLightColor,
    this.label,
  });

  final Color color;
  final String? label;

  Future<void> _handleRequest(BuildContext context) async {
    final hasAddress = await ensureCustomerAddress(context);
    if (!hasAddress || !context.mounted) return;

    final cubit = context.read<PickupCubit>();
    await cubit.requestPickup();
    if (!context.mounted) return;
    final requestSucceeded = cubit.state.maybeWhen(
      pending: (_) => true,
      orElse: () => false,
    );
    if (requestSucceeded) {
      showToastSnackBar(
        context,
        message: LocaleKeys.pickup_request_submitted.tr(),
        isError: false,
      );
    }
  }

  String _getFailureMessage(PickupFailureReason reason, String rawMessage) {
    switch (reason) {
      case PickupFailureReason.allowanceUsed:
        return LocaleKeys.pickup_allowance_used.tr();
      case PickupFailureReason.noActiveSubscription:
        return LocaleKeys.pickup_no_active_subscription.tr();
      case PickupFailureReason.addressMissing:
        return LocaleKeys.pickup_address_missing.tr();
      case PickupFailureReason.planMisconfigured:
        return LocaleKeys.pickup_plan_misconfigured.tr();
      case PickupFailureReason.sessionExpired:
        return LocaleKeys.pickup_session_expired.tr();
      case PickupFailureReason.alreadyPending:
        return LocaleKeys.pickup_already_pending.tr();
      case PickupFailureReason.unknown:
        return rawMessage.isNotEmpty
            ? rawMessage
            : LocaleKeys.pickup_could_not_request.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayLabel = label ?? LocaleKeys.request_pickup.tr();

    return BlocConsumer<PickupCubit, PickupState>(
      listener: (context, state) {
        state.whenOrNull(
          failure: (reason, rawMessage) {
            final msg = _getFailureMessage(reason, rawMessage);
            showToastSnackBar(context, message: msg, isError: true);
          },
        );
      },
      builder: (context, state) {
        final isLoading = state.maybeWhen(
          loading: () => true,
          orElse: () => false,
        );

        return ElevatedButton(
          onPressed: isLoading ? null : () => _handleRequest(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: AppColors.whiteColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.whiteColor,
                  ),
                )
              : Text(
                  displayLabel,
                  style: ThemingTypography.styleBold16(context)
                      .copyWith(color: AppColors.whiteColor),
                ),
        );
      },
    );
  }
}
