import 'package:bekia_pay/app/dependency_injection/dependency_injection.dart';
import 'package:bekia_pay/app/router/app_routes.dart';
import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/shared/logic/cubits/points/points_cubit/points_cubit.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/show_toast_snack_bar.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/auth/presentation/cubits/google_sign_in_cubit.dart';
import 'package:bekia_pay/features/cart/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DependencyInjection.getIt<GoogleSignInCubit>(),
      child: const _GoogleSignInButtonBody(),
    );
  }
}

class _GoogleSignInButtonBody extends StatelessWidget {
  const _GoogleSignInButtonBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GoogleSignInCubit, GoogleSignInState>(
      listener: (context, state) {
        if (state.status == GoogleSignInStatus.success) {
          DependencyInjection.getIt<PointsCubit>().getPoints();
          DependencyInjection.getIt<CartCubit>().loadCart();
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.home.route,
            (route) => false,
          );
        } else if (state.status == GoogleSignInStatus.failure) {
          showToastSnackBar(
            context,
            message: state.message ?? LocaleKeys.something_went_wrong.tr(),
          );
        }
      },
      builder: (context, state) {
        final isWaiting = state.status == GoogleSignInStatus.waiting;
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: isWaiting
                ? null
                : () => context.read<GoogleSignInCubit>().signIn(),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.whiteColor,
              side: const BorderSide(color: Color(0xFFDADCE0)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: isWaiting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Placeholder for Google's own "G" asset; swap it in
                      // before the Play listing, their branding rules ask for
                      // the official mark.
                      Text(
                        'G',
                        style: ThemingTypography.styleBold20(context).copyWith(
                          color: const Color(0xFF4285F4),
                        ),
                      ),
                      12.hGap,
                      Text(
                        LocaleKeys.continue_with_google.tr(),
                        style: ThemingTypography.styleRegular14(
                          context,
                        ).copyWith(color: AppColors.blackColor),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
