import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/cart/domain/entities/cart_item_entity.dart';
import 'package:bekia_pay/features/orders/domain/entities/order_item_request.dart';
import 'package:bekia_pay/features/orders/domain/use_cases/place_order_use_case.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'check_out_cubit.freezed.dart';
part 'check_out_state.dart';

class CheckOutCubit extends Cubit<CheckOutState> {
  final PlaceOrderUseCase _placeOrder;

  CheckOutCubit(this._placeOrder) : super(const CheckOutState.initial());

  Future<void> checkOut({required List<CartItemEntity> items}) async {
    emit(const CheckOutState.loading());
    try {
      await _placeOrder(
        items: items
            .map(
              (item) => OrderItemRequest(
                productId: item.productId,
                quantity: item.quantity,
              ),
            )
            .toList(growable: false),
      );
      if (!isClosed) emit(const CheckOutState.success());
    } catch (error) {
      final text = error.toString();
      if (!isClosed) {
        emit(
          CheckOutState.failure(
            // The database refuses an order with no address; say so in words
            // rather than showing the Postgrest error.
            text.contains('delivery address')
                ? LocaleKeys.address_required_for_order.tr()
                : text,
          ),
        );
      }
    }
  }

  void reset() {
    if (!isClosed) {
      emit(const CheckOutState.initial());
    }
  }
}
