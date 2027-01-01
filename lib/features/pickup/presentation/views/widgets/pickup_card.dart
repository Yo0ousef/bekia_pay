import 'package:bekia_pay/app/router/app_routes.dart';
import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/shared/logic/cubits/points/points_cubit/points_cubit.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PickupCard extends StatelessWidget {
  const PickupCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PickupCubit, PickupState>(
      builder: (context, state) {
        final pickup = state.maybeWhen(
          pending: (pickup) => pickup,
          orElse: () => null,
        );
        final requestedAt = pickup?.requestedAt ?? pickup?.createdAt;
        final subtitle = pickup == null
            ? LocaleKeys.request_a_pickup.tr()
            : requestedAt == null
            ? LocaleKeys.pending_pickup.tr()
            : '${LocaleKeys.pending_pickup.tr()} · '
                  '${DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(requestedAt.toLocal())}';
        final isLoading = state.maybeWhen(
          loading: () => true,
          orElse: () => false,
        );
        return Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: AppColors.blackColor.withValues(alpha: .1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .3),
                blurRadius: 5,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () async {
              await Navigator.pushNamed(context, AppRoutes.pickup.route);
              if (context.mounted) {
                context.read<PointsCubit>().getPoints();
                context.read<PickupCubit>().loadCurrent();
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    color: AppColors.redColor,
                  ),
                  14.hGap,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LocaleKeys.pickup.tr(),
                          style: ThemingTypography.styleBold16(context),
                        ),
                        4.vGap,
                        Text(subtitle),
                      ],
                    ),
                  ),
                  if (isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
