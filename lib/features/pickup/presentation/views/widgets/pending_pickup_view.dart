import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class PendingPickupView extends StatelessWidget {
  const PendingPickupView({super.key, required this.pickup});

  final PickupEntity pickup;

  @override
  Widget build(BuildContext context) {
    final requestedAt = pickup.requestedAt ?? pickup.createdAt;
    final locale = Localizations.localeOf(context).toString();
    final formattedDate = requestedAt == null
        ? '—'
        : DateFormat.yMMMd(locale).format(requestedAt.toLocal());
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.blackColor.withValues(alpha: .1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .3),
            blurRadius: 5,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryLightColor.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${LocaleKeys.status.tr()}: '
                '${LocaleKeys.pending_pickup.tr()}',
                style: const TextStyle(
                  color: AppColors.primaryLightColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            20.vGap,
            Text(
              LocaleKeys.requested_on.tr(),
              style: ThemingTypography.styleRegular14(context)
                  .copyWith(color: AppColors.blackColor),
            ),
            4.vGap,
            Text(
              formattedDate,
              style: ThemingTypography.styleBold20(context)
                  .copyWith(color: AppColors.blackColor),
            ),
            if (pickup.completedAt != null && pickup.pointsAwarded != null) ...[
              20.vGap,
              Text(
                '${LocaleKeys.points_awarded.tr()}: ${pickup.pointsAwarded}',
                style: ThemingTypography.styleBold16(context)
                    .copyWith(color: AppColors.blackColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
