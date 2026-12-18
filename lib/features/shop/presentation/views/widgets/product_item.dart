import 'dart:async';

import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/shared/widgets/product_image.dart';
import 'package:bekia_pay/core/utils/extensions/context_extensions.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:bekia_pay/features/favourites/presentation/cubit/favourite_cubit.dart';
import 'package:bekia_pay/features/shop/domain/entities/product_entity.dart';
import 'package:bekia_pay/features/cart/domain/entities/cart_item_entity.dart';
import 'package:bekia_pay/features/shop/presentation/cubits/counter_cubit/counter_cubit.dart';
import 'package:bekia_pay/features/shop/presentation/cubits/products_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bekia_pay/core/utils/show_toast_snack_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductItem extends StatelessWidget {
  final ProductEntity product;

  const ProductItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return BlocProvider(
      create: (context) => CounterCubit(),
      child: Container(
        width: double.infinity,
        height: context.screenHeight * 0.20,
        margin: .symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: .circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.disableLightColor,
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            ProductImage(imageUrl: product.imageUrl),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  product.productName,
                  style: ThemingTypography.styleMedium14(context)
                      .copyWith(color: AppColors.blackColor),
                ),
                8.vGap,
                BlocBuilder<CounterCubit, int>(
                  builder: (context, state) {
                    return Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            context.read<CounterCubit>().decrement();
                          },
                          icon: Icon(Icons.remove),
                        ),
                        Text('$state', style: TextStyle(fontSize: 16)),
                        IconButton(
                          onPressed: () {
                            if (product.quantityAvailable > 0 &&
                                state < product.quantityAvailable) {
                              context.read<CounterCubit>().increment();
                            }
                          },
                          icon: Icon(Icons.add),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BlocBuilder<FavouriteCubit, FavouriteState>(
                  builder: (context, state) {
                    final isReady = state.maybeWhen(
                      success: (_) => true,
                      orElse: () => false,
                    );
                    final isFav = state.maybeWhen(
                      success: (favoriteIds) =>
                          favoriteIds.contains(product.id),
                      orElse: () => false,
                    );
                    return IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav
                            ? AppColors.redColor
                            : AppColors.disableDarkColor,
                      ),
                      onPressed: isReady
                          ? () async {
                              final succeeded = await context
                                  .read<FavouriteCubit>()
                                  .toggleFavorite(product.id);
                              if (!context.mounted) return;
                              showToastSnackBar(
                                context,
                                message: succeeded
                                    ? isFav
                                          ? LocaleKeys.removed_from_fav.tr()
                                          : LocaleKeys.added_to_fav.tr()
                                    : LocaleKeys.something_went_wrong.tr(),
                              );
                            }
                          : null,
                    );
                  },
                ),
                Row(
                  children: [
                    Padding(
                      padding: .symmetric(horizontal: 4.0),
                      child: Text(
                        product.pricePoints.toString(),
                        style: ThemingTypography.styleBold20(context)
                            .copyWith(color: AppColors.secondaryDarkColor),
                      ),
                    ),
                    Icon(Icons.stars, color: AppColors.redColor),
                  ],
                ),
                20.vGap,
                BlocBuilder<CounterCubit, int>(
                  builder: (context, counterState) {
                    final bool isButtonDisabled =
                        product.quantityAvailable == 0 || counterState == 0;

                    return TextButton(
                      style: isButtonDisabled
                          ? ElevatedButton.styleFrom(
                              backgroundColor: AppColors.disableDarkColor,
                            )
                          : ElevatedButton.styleFrom(
                              backgroundColor: AppColors.redColor,
                            ),
                      onPressed: isButtonDisabled
                          ? null
                          : () {
                              final cartItem = CartItemEntity(
                                productId: product.id,
                                name: product.productName,
                                quantity: counterState,
                                imageUrl: product.imageUrl,
                                pricePoints: product.finalPricePoints,
                              );
                              unawaited(context.read<CartCubit>().addItem(cartItem));
                              // ✅ Update local UI immediately
                              context.read<ProductsCubit>().updateLocalQuantity(
                                product.id,
                                -counterState,
                              );
                              context.read<CounterCubit>().reset();
                              showToastSnackBar(
                                context,
                                message: LocaleKeys.added_to_cart.tr(),
                              );
                            },
                      child: Text(
                        product.quantityAvailable == 0
                            ? LocaleKeys.sold_out.tr()
                            : LocaleKeys.add_to_cart.tr(),
                        style: isButtonDisabled
                            ? ThemingTypography.styleRegular14(context)
                                  .copyWith(color: AppColors.disableDarkColor)
                            : ThemingTypography.styleRegular14(context),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
