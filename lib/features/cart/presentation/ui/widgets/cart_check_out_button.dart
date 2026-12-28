import 'dart:async';

import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/core/shared/logic/cubits/points/points_cubit/points_cubit.dart';
import 'package:bekia_pay/core/utils/constants/app_constants.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/extensions/widget_extensions.dart';
import 'package:bekia_pay/core/utils/show_toast_snack_bar.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_cubit/cart_state.dart';
import 'package:bekia_pay/features/cart/presentation/logic/check_out_cubit/check_out_cubit.dart';
import 'package:bekia_pay/features/options/presentation/ui/widgets/customer_address_gate.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class CartCheckOutButton extends StatelessWidget {
  const CartCheckOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          final cartItems = cartState.items;
          if (cartItems.isEmpty) return const SizedBox.shrink();
          return BlocConsumer<CheckOutCubit, CheckOutState>(
            listener: (context, checkoutState) {
              checkoutState.whenOrNull(
                success: () {
                  unawaited(context.read<CartCubit>().clearCart());
                  context.read<PointsCubit>().getPoints();
                  context.read<CheckOutCubit>().reset();
                  showToastSnackBar(
                    context,
                    message: LocaleKeys.order_placed.tr(),
                  );
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                failure: (message) {
                  context.read<CheckOutCubit>().reset();
                  showToastSnackBar(context, message: message);
                },
              );
            },
            builder: (context, checkoutState) {
              final totalPoints = cartState.totalPoints;
              final isAfterLimit = DateTime.now().day >= 25;
              final bool isLoading = checkoutState.maybeWhen(
                loading: () => true,
                orElse: () => false,
              );
              return BlocBuilder<PointsCubit, PointsState>(
                builder: (context, state) {
                  return state.maybeWhen(
                    loading: () {
                      return AppConstants.loading;
                    },
                    success: (points) {
                      final num userPoints = points;
                      final isInsufficient = (userPoints < totalPoints);
                      final bool isDisabled =
                          isAfterLimit || isLoading || cartState.isSaving;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: LocaleKeys.pay_total_of.tr(),
                                  style: TextStyle(color: AppColors.blackColor),
                                ),
                                TextSpan(
                                  text: " ${totalPoints.toString()} ",
                                  style: TextStyle(color: AppColors.redColor),
                                ),
                                TextSpan(
                                  text: LocaleKeys.points.tr(),
                                  style: TextStyle(color: AppColors.blackColor),
                                ),
                              ],
                            ),
                          ),
                          4.vGap,
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: LocaleKeys.you_have.tr(),
                                  style: TextStyle(color: AppColors.blackColor),
                                ),
                                TextSpan(
                                  text: " ${userPoints.toString()} ",
                                  style: TextStyle(color: AppColors.greenColor),
                                ),
                                TextSpan(
                                  text: LocaleKeys.points.tr(),
                                  style: TextStyle(color: AppColors.blackColor),
                                ),
                              ],
                            ),
                          ),
                          8.vGap,
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isAfterLimit
                                    ? AppColors.disableDarkColor
                                    : AppColors.primaryLightColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: isDisabled
                                  ? null
                                  : () async {
                                      if (isInsufficient) {
                                        showToastSnackBar(
                                          context,
                                          message: LocaleKeys
                                              .insufficient_points
                                              .tr(),
                                        );
                                        return;
                                      }
                                      final hasAddress =
                                          await ensureCustomerAddress(context);
                                      if (!hasAddress || !context.mounted) {
                                        return;
                                      }
                                      context.read<CheckOutCubit>().checkOut(
                                        items: cartItems,
                                      );
                                    },
                              child: isLoading
                                  ? AppConstants.loading.center
                                  : Text(LocaleKeys.order_now.tr()),
                            ),
                          ),
                        ],
                      );
                    },
                    orElse: () {
                      return Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isAfterLimit
                                    ? AppColors.disableDarkColor
                                    : AppColors.primaryLightColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {},
                              child: Text(
                                "${LocaleKeys.materials.tr()} $totalPoints",
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
