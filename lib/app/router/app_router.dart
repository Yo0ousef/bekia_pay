import 'package:bekia_pay/app/dependency_injection/dependency_injection.dart';
import 'package:bekia_pay/core/shared/logic/cubits/points/points_cubit/points_cubit.dart';
import 'package:bekia_pay/features/auth/presentation/views/auth_view.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_count_cubit.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:bekia_pay/features/cart/presentation/logic/check_out_cubit/check_out_cubit.dart';
import 'package:bekia_pay/features/cart/presentation/ui/cart_view.dart';
import 'package:bekia_pay/features/error/error_view.dart';
import 'package:bekia_pay/features/favourites/presentation/cubit/favourite_cubit.dart';
import 'package:bekia_pay/features/favourites/presentation/views/favourites_view.dart';
import 'package:bekia_pay/features/gate/gate_view.dart';
import 'package:bekia_pay/features/home/domain/entities/offer_entity.dart';
import 'package:bekia_pay/features/home/presentation/cubits/home_navigation_cubit.dart';
import 'package:bekia_pay/features/home/presentation/cubits/offers_cubit.dart';
import 'package:bekia_pay/features/home/presentation/views/home_view.dart';
import 'package:bekia_pay/features/materials/presentation/cubits/materials_cubit.dart';
import 'package:bekia_pay/features/materials/presentation/views/materials_view.dart';
import 'package:bekia_pay/features/offer_details/offer_details_view.dart';
import 'package:bekia_pay/features/on_boarding/presentation/cubits/boarding_cubit.dart';
import 'package:bekia_pay/features/on_boarding/presentation/views/on_boarding_view.dart';
import 'package:bekia_pay/features/options/presentation/logic/sign_out_cubit/sign_out_cubit.dart';
import 'package:bekia_pay/features/options/presentation/logic/user_profile_cubit/user_profile_cubit.dart';
import 'package:bekia_pay/features/orders/domain/entities/order_entity.dart';
import 'package:bekia_pay/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:bekia_pay/features/orders/presentation/views/order_details_view.dart';
import 'package:bekia_pay/features/orders/presentation/views/orders_view.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_history_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/views/pickup_view.dart';
import 'package:bekia_pay/features/shop/presentation/cubits/products_cubit.dart';
import 'package:bekia_pay/features/shop/presentation/views/shop_view.dart';
import 'package:bekia_pay/features/subscription/presentation/cubits/subscription_cubit.dart';
import 'package:bekia_pay/features/subscription/presentation/views/subscription_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route onGeneratedRoute(RouteSettings settings) {
    switch (AppRoutes.fromRoute(settings.name)) {
      case AppRoutes.auth:
        return MaterialPageRoute(builder: (context) => const AuthView());
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    DependencyInjection.getIt<OffersCubit>()..fetchOffers(),
              ),
              BlocProvider.value(value: DependencyInjection.getIt<CartCubit>()),
              BlocProvider(
                create: (_) => DependencyInjection.getIt<CartCountCubit>(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<PointsCubit>()..getPoints(),
              ),
              BlocProvider(create: (_) => HomeNavigationCubit()),
              BlocProvider(
                create: (_) => DependencyInjection.getIt<UserProfileCubit>(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<PickupCubit>(),
              ),
              BlocProvider(
                create: (_) => DependencyInjection.getIt<SubscriptionCubit>(),
              ),
              BlocProvider(
                create: (_) => DependencyInjection.getIt<SignOutCubit>(),
              ),
            ],
            child: const HomeView(),
          ),
        );
      case AppRoutes.gate:
        return MaterialPageRoute(builder: (context) => const GateView());
      case AppRoutes.offerDetails:
        final offer = settings.arguments as OfferEntity;
        return MaterialPageRoute(
          builder: (context) => OfferDetailsView(offer: offer),
        );
      case AppRoutes.subscription:
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => DependencyInjection.getIt<SubscriptionCubit>(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<PickupCubit>(),
              ),
            ],
            child: const SubscriptionView(),
          ),
        );
      case AppRoutes.pickup:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(
                value: DependencyInjection.getIt<PickupCubit>(),
              ),
              BlocProvider(
                create: (_) =>
                    DependencyInjection.getIt<PickupHistoryCubit>()
                      ..fetchHistory(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<PointsCubit>()..getPoints(),
              ),
            ],
            child: const PickupView(),
          ),
        );
      case AppRoutes.shop:
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider.value(
                value: DependencyInjection.getIt<ProductsCubit>(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<FavouriteCubit>()
                  ..getFavourites(),
              ),
              BlocProvider.value(value: DependencyInjection.getIt<CartCubit>()),
            ],

            child: const ShopView(),
          ),
        );
      case AppRoutes.materials:
        return MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: DependencyInjection.getIt<MaterialsCubit>(),
            child: const MaterialsView(),
          ),
        );
      case AppRoutes.onBoarding:
        return MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: DependencyInjection.getIt<BoardingCubit>(),
            child: const OnBoardingView(),
          ),
        );
      case AppRoutes.cart:
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider.value(
                value: DependencyInjection.getIt<CheckOutCubit>(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<PointsCubit>()..getPoints(),
              ),
              BlocProvider.value(value: DependencyInjection.getIt<CartCubit>()),
            ],
            child: const CartView(),
          ),
        );
      case AppRoutes.favourites:
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider.value(
                value: DependencyInjection.getIt<ProductsCubit>(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<FavouriteCubit>()
                  ..getFavourites(),
              ),
              BlocProvider.value(value: DependencyInjection.getIt<CartCubit>()),
            ],
            child: const FavouritesView(),
          ),
        );
      case AppRoutes.orders:
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    DependencyInjection.getIt<OrdersCubit>()..fetchOrders(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<PointsCubit>()..getPoints(),
              ),
            ],
            child: const OrdersView(),
          ),
        );
      case AppRoutes.orderDetails:
        final order = settings.arguments as OrderEntity;
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => DependencyInjection.getIt<OrdersCubit>(),
              ),
              BlocProvider.value(
                value: DependencyInjection.getIt<PointsCubit>()..getPoints(),
              ),
            ],
            child: OrderDetailsView(order: order),
          ),
        );
      default:
        return MaterialPageRoute(builder: (context) => const ErrorView());
    }
  }
}
