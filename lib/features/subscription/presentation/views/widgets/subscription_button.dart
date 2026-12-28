import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/show_toast_snack_bar.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/options/presentation/ui/widgets/customer_address_gate.dart';
import 'package:bekia_pay/features/subscription/domain/entities/subscription_plan_entity.dart';
import 'package:bekia_pay/features/subscription/presentation/cubits/subscription_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SubscriptionButton extends StatefulWidget {
  const SubscriptionButton({
    super.key,
    required this.plan,
    required this.color,
    this.isCancelRequest = false,
  });

  final SubscriptionPlanEntity plan;
  final Color color;
  final bool isCancelRequest;

  @override
  State<SubscriptionButton> createState() => _SubscriptionButtonState();
}

class _SubscriptionButtonState extends State<SubscriptionButton> {
  bool _isLoading = false;

  Future<void> _subscribe() async {
    if (_isLoading) return;
    final cubit = context.read<SubscriptionCubit>();
    setState(() => _isLoading = true);
    String? message;
    try {
      if (widget.isCancelRequest) {
        await cubit.cancelRequest();
        message = 'Subscription request cancelled.';
      } else {
        // A subscription is what makes a pickup possible, so the address is
        // asked for here and nowhere earlier.
        final hasAddress = await ensureCustomerAddress(context);
        if (!hasAddress) return;
        await cubit.subscribe(widget.plan.id);
        message = 'Subscription request placed. Pay cash on delivery.';
      }
    } catch (error, stackTrace) {
      debugPrint('Subscription request failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      message = error.toString().contains('delivery address')
          ? LocaleKeys.address_required_for_subscription.tr()
          : 'Could not place subscription request: $error';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    if (!mounted) return;
    final text = message;
    if (text == null) return;
    showToastSnackBar(context, message: message, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _isLoading ? null : _subscribe,
      style: ElevatedButton.styleFrom(
        backgroundColor: widget.color,
        foregroundColor: AppColors.whiteColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
      child: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.whiteColor,
              ),
            )
          : Text(
              widget.isCancelRequest
                  ? LocaleKeys.cancel.tr()
                  : LocaleKeys.subscribe.tr(),
              style: ThemingTypography.styleBold16(context)
                  .copyWith(color: AppColors.whiteColor),
            ),
    );
  }
}
