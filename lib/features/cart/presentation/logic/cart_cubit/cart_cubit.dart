import 'dart:async';

import 'package:bekia_pay/features/cart/domain/entities/cart_item_entity.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/add_item_use_case.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/clear_cart_use_case.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/get_cart_items_use_case.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/remove_item_use_case.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_cubit/cart_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  final GetCartItemsUseCase getCartItemsUseCase;
  final AddItemUseCase addItemUseCase;
  final RemoveItemUseCase removeItemUseCase;
  final ClearCartUseCase clearCartUseCase;
  late final Future<void> _initialLoad;
  Future<void> _lock = Future<void>.value();

  CartCubit({
    required this.getCartItemsUseCase,
    required this.addItemUseCase,
    required this.removeItemUseCase,
    required this.clearCartUseCase,
  }) : super(const CartState(isLoading: true)) {
    _initialLoad = loadCart();
  }

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final previousLock = _lock;
    final completer = Completer<void>();
    _lock = completer.future;

    return previousLock.then((_) async {
      return await action();
    }).whenComplete(() {
      completer.complete();
    });
  }

  Future<void> loadCart() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final items = await getCartItemsUseCase();
      if (!isClosed) {
        emit(state.copyWith(items: items, isLoading: false, clearError: true));
      }
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
      }
    }
  }

  Future<void> addItem(CartItemEntity item) => _enqueue(() async {
    await _initialLoad;
    if (isClosed) return;
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      final items = await addItemUseCase(item);
      if (!isClosed) emit(state.copyWith(items: items, isSaving: false));
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, errorMessage: error.toString()));
      }
    }
  });

  Future<void> removeItem(CartItemEntity item) => _enqueue(() async {
    await _initialLoad;
    if (isClosed) return;
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      final items = await removeItemUseCase(item.productId);
      if (!isClosed) emit(state.copyWith(items: items, isSaving: false));
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, errorMessage: error.toString()));
      }
    }
  });

  Future<void> clearCart() => _enqueue(() async {
    await _initialLoad;
    if (isClosed) return;
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await clearCartUseCase();
      if (!isClosed) {
        emit(
          state.copyWith(items: const [], isSaving: false, clearError: true),
        );
      }
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, errorMessage: error.toString()));
      }
    }
  });
}
