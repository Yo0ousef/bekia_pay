import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/show_toast_snack_bar.dart';
import 'package:bekia_pay/features/options/presentation/ui/widgets/customer_address_gate.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class RequestPickupButton extends StatelessWidget {
  const RequestPickupButton({
    super.key,
    this.color = AppColors.primaryLightColor,
    this.label = 'Request Pickup',
  });

  final Color color;
  final String label;

  Future<void> _handleRequest(BuildContext context) async {
    final hasAddress = await ensureCustomerAddress(context);
    if (!hasAddress || !context.mounted) return;

    await context.read<PickupCubit>().requestPickup();
  }

  String _getFailureMessage(PickupFailureReason reason, String rawMessage) {
    switch (reason) {
      case PickupFailureReason.allowanceUsed:
        return 'Weekly pickup allowance already used for this period.';
      case PickupFailureReason.noActiveSubscription:
        return 'No active subscription. Please subscribe first.';
      case PickupFailureReason.addressMissing:
        return 'Add your delivery address before requesting a pickup.';
      case PickupFailureReason.planMisconfigured:
        return 'Weekly allowance is misconfigured on your plan.';
      case PickupFailureReason.sessionExpired:
        return 'Session expired. Please sign in again.';
      case PickupFailureReason.alreadyPending:
        return 'You already have a pending pickup request.';
      case PickupFailureReason.unknown:
        return rawMessage.isNotEmpty ? rawMessage : 'Could not request pickup.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PickupCubit, PickupState>(
      listener: (context, state) {
        state.whenOrNull(
          success: (_) {
            showToastSnackBar(
              context,
              message: 'Pickup request submitted successfully!',
              isError: false,
            );
          },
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
                  label,
                  style: ThemingTypography.styleBold16(context)
                      .copyWith(color: AppColors.whiteColor),
                ),
        );
      },
    );
  }
}
