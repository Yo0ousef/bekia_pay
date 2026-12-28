import 'package:bekia_pay/features/cart/domain/entities/cart_item_entity.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/add_item_use_case.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/clear_cart_use_case.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/get_cart_items_use_case.dart';
import 'package:bekia_pay/features/cart/domain/use_cases/remove_item_use_case.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_count_cubit.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeGetCartItemsUseCase implements GetCartItemsUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<List<CartItemEntity>> call() async => [];
}

class FakeAddItemUseCase implements AddItemUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<List<CartItemEntity>> call(CartItemEntity item) async => [item];
}

class FakeRemoveItemUseCase implements RemoveItemUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<List<CartItemEntity>> call(String productId) async => [];
}

class FakeClearCartUseCase implements ClearCartUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<List<CartItemEntity>> call() async => [];
}

void main() {
  late CartCubit cartCubit;
  late CartCountCubit cartCountCubit;

  setUp(() {
    cartCubit = CartCubit(
      getCartItemsUseCase: FakeGetCartItemsUseCase(),
      addItemUseCase: FakeAddItemUseCase(),
      removeItemUseCase: FakeRemoveItemUseCase(),
      clearCartUseCase: FakeClearCartUseCase(),
    );
    cartCountCubit = CartCountCubit(cartCubit);
  });

  tearDown(() async {
    await cartCountCubit.close();
    await cartCubit.close();
  });

  test('emits new count when CartCubit state changes', () async {
    const item = CartItemEntity(
      productId: 'p1',
      name: 'Item 1',
      quantity: 1,
      imageUrl: 'http://image.png',
      pricePoints: 10,
    );

    await cartCubit.addItem(item);
    await Future.delayed(Duration.zero);
    expect(cartCountCubit.state, equals(1));
  });

  test('does not throw when CartCubit emits after CartCountCubit is closed', () async {
    await cartCountCubit.close();

    const item = CartItemEntity(
      productId: 'p2',
      name: 'Item 2',
      quantity: 1,
      imageUrl: 'http://image.png',
      pricePoints: 20,
    );

    expect(() => cartCubit.addItem(item), returnsNormally);
  });
}
