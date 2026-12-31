import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/extensions/context_extensions.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/subscription/domain/entities/subscription_plan_entity.dart';
import 'package:bekia_pay/features/subscription/presentation/cubits/subscription_cubit.dart';
import 'package:bekia_pay/features/subscription/presentation/views/widgets/subscription_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubscriptionPlanCard extends StatelessWidget {
  final SubscriptionPlanEntity plan;
  final Color color;

  const SubscriptionPlanCard({
    super.key,
    required this.plan,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale == Locale("ar");
    final prefix = isAr ? 'ar' : 'en';
    final features = plan.features.entries
        .where((entry) => entry.key.toLowerCase().startsWith(prefix))
        .map((entry) => entry.value.toString())
        .toList();

    final title = plan.title[isAr ? 'ar' : 'en']?.toString() ?? '';
    final description = plan.description[isAr ? 'ar' : 'en']?.toString() ?? '';

    final cubit = context.watch<SubscriptionCubit>();
    final state = cubit.state;
    final currentSubscription = cubit.currentSubscription;
    final bool isBasic = plan.id == 'basic';
    final bool doesUserHaveAPlan = currentSubscription != null;
    final bool isActive = state.maybeWhen(
      success: (subscriptions, activeSubscriptionId) =>
          isBasic
              ? activeSubscriptionId == null
              : activeSubscriptionId == plan.id &&
                currentSubscription?.status == 'active',
      orElse: () => false,
    );
    final bool isPendingRequest =
        !isBasic &&
        currentSubscription?.planId == plan.id &&
        currentSubscription?.status == 'pending';
    final remainingDays = currentSubscription?.expiresAt
        ?.difference(DateTime.now().toUtc())
        .inSeconds;
    final remainingDaysRoundedUp = remainingDays != null && remainingDays > 0
        ? (remainingDays / 86400).ceil()
        : 0;

    return Container(
      width: context.screenWidth * .8,
      padding: .all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(24),
        border: (plan.isPopular || isActive)
            ? Border.all(color: color, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withAlpha(50),
            blurRadius: 5,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (plan.isPopular)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    LocaleKeys.most_popular.tr(),
                    style: ThemingTypography.styleBold16(context)
                        .copyWith(color: color, fontSize: 10, letterSpacing: 1),
                  ),
                ),
              if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    LocaleKeys.active.tr(),
                    style: ThemingTypography.styleBold16(context)
                        .copyWith(color: AppColors.greenColor, fontSize: 10),
                  ),
                ),
            ],
          ),
          if (isPendingRequest)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                isAr ? 'الاشتراك قيد الانتظار' : 'Request pending',
                style: ThemingTypography.styleRegular14(context),
              ),
            ),
          if (isActive && !isBasic)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                isAr
                    ? 'الأيام المتبقية: $remainingDaysRoundedUp'
                    : 'Remaining days: $remainingDaysRoundedUp',
                style: ThemingTypography.styleRegular14(context),
              ),
            ),
          12.vGap,
          Text(
            title,
            style: ThemingTypography.styleBold20(context)
                .copyWith(color: color),
          ),
          8.vGap,
          Text(
            isBasic
                ? (isAr ? 'مجاناً' : 'Free')
                : "${plan.price}\$ /${LocaleKeys.month.tr()}",
            style: ThemingTypography.styleBold24(context)
                .copyWith(fontSize: 32, color: AppColors.blackColor),
          ),
          if (description.isNotEmpty)
            Text(
              description,
              style: ThemingTypography.styleRegular14(context)
                  .copyWith(color: AppColors.blackColor),
            ),
          8.vGap,
          const Divider(),
          24.vGap,
          Expanded(
            child: ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: features.length,
              separatorBuilder: (context, index) => 12.vGap,
              itemBuilder: (context, index) {
                return Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 18, color: color),
                    12.hGap,
                    Expanded(
                      child: Text(
                        features[index],
                        style: ThemingTypography.styleRegular14(context)
                            .copyWith(
                              color: AppColors.blackColor,
                              fontFamily: 'Noto',
                            ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          24.vGap,
          SizedBox(
            width: double.infinity,
            height: 50,
            child: isPendingRequest
                ? SubscriptionButton(
                    plan: plan,
                    color: color,
                    isCancelRequest: true,
                  )
                : isActive
                ? OutlinedButton(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: color),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      LocaleKeys.current_plan.tr(),
                      style: ThemingTypography.styleRegular14(context)
                          .copyWith(color: color),
                    ),
                  )
                : doesUserHaveAPlan
                ? OutlinedButton(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: color),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(LocaleKeys.already_have_plan.tr()),
                  )
                : SubscriptionButton(plan: plan, color: color),
          ),
        ],
      ),
    );
  }
}
