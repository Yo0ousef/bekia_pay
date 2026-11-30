import 'package:bekia_pay/app/dependency_injection/dependency_injection.dart';
import 'package:bekia_pay/core/shared/logic/cubits/points/points_cubit/points_cubit.dart';
import 'package:bekia_pay/core/shared/logic/visibility_cubit.dart';
import 'package:bekia_pay/features/auth/presentation/cubits/forgot_password_cubit.dart';
import 'package:bekia_pay/features/auth/presentation/cubits/sign_in_cubit.dart';
import 'package:bekia_pay/features/auth/presentation/cubits/sign_up_cubit.dart';
import 'package:bekia_pay/features/auth/domain/use_cases/send_password_reset_email_use_case.dart';
import 'package:bekia_pay/features/auth/presentation/views/forgot_password_view.dart';
import 'package:bekia_pay/features/auth/presentation/views/sign_in_view.dart';
import 'package:bekia_pay/features/auth/presentation/views/sign_up_view.dart';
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
import 'package:bekia_pay/features/options/domain/entities/user_entity.dart';
import 'package:bekia_pay/features/options/presentation/controllers/change_password_form_controller.dart';
import 'package:bekia_pay/features/options/presentation/controllers/edit_profile_form_controller.dart';
import 'package:bekia_pay/features/options/presentation/logic/sign_out_cubit/sign_out_cubit.dart';
import 'package:bekia_pay/features/options/presentation/logic/update_password_cubit/update_password_cubit.dart';
import 'package:bekia_pay/features/options/presentation/logic/user_profile_cubit/user_profile_cubit.dart';
import 'package:bekia_pay/features/options/presentation/ui/change_password_view.dart';
import 'package:bekia_pay/features/options/presentation/ui/edit_profile_view.dart';
import 'package:bekia_pay/features/orders/domain/entities/order_entity.dart';
import 'package:bekia_pay/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:bekia_pay/features/orders/presentation/views/order_details_view.dart';
import 'package:bekia_pay/features/orders/presentation/views/orders_view.dart';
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
                value: DependencyInjection.getIt<PointsCubit>(),
              ),
              BlocProvider(create: (_) => HomeNavigationCubit()),
              BlocProvider(
                create: (_) => DependencyInjection.getIt<UserProfileCubit>(),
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
      case AppRoutes.signIn:
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => DependencyInjection.getIt<SignInCubit>(),
              ),
              BlocProvider(
                create: (_) => DependencyInjection.getIt<VisibilityCubit>(),
              ),
            ],
            child: const SignInView(),
          ),
        );
      case AppRoutes.signUp:
        return MaterialPageRoute(
          builder: (context) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => DependencyInjection.getIt<SignUpCubit>(),
              ),
            ],
            child: const SignUpView(),
          ),
        );
      case AppRoutes.forgotPassword:
        final initialEmail = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => ForgotPasswordCubit(
              DependencyInjection.getIt<SendPasswordResetEmailUseCase>(),
              initialEmail: initialEmail,
            ),
            child: const ForgotPasswordView(),
          ),
        );
      case AppRoutes.subscription:
        return MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (_) => DependencyInjection.getIt<SubscriptionCubit>(),
            child: const SubscriptionView(),
          ),
        );
      case AppRoutes.profileSettings:
        final user = settings.arguments as UserEntity;
        return MaterialPageRoute(
          builder: (_) => RepositoryProvider(
            create: (_) => EditProfileFormController(user),
            dispose: (controller) => controller.dispose(),
            child: BlocProvider(
              create: (_) => DependencyInjection.getIt<UserProfileCubit>(),
              child: const EditProfileView(),
            ),
          ),
        );
      case AppRoutes.changePassword:
        return MaterialPageRoute(
          builder: (_) => RepositoryProvider(
            create: (_) => ChangePasswordFormController(),
            dispose: (controller) => controller.dispose(),
            child: BlocProvider(
              create: (_) => DependencyInjection.getIt<UpdatePasswordCubit>(),
              child: const ChangePasswordView(),
            ),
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
                value: DependencyInjection.getIt<PointsCubit>(),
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
                value: DependencyInjection.getIt<PointsCubit>(),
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
                value: DependencyInjection.getIt<PointsCubit>(),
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
