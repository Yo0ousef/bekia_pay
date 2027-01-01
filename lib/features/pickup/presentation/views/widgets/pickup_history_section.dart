import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_history_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PickupHistorySection extends StatelessWidget {
  const PickupHistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          LocaleKeys.pickup_history.tr(),
          style: ThemingTypography.styleBold20(context),
        ),
        12.vGap,
        BlocBuilder<PickupHistoryCubit, PickupHistoryState>(
          builder: (context, state) {
            return state.when(
              idle: () => const SizedBox.shrink(),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              success: (history) {
                if (history.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      LocaleKeys.no_pickup_history.tr(),
                      style: ThemingTypography.styleRegular14(context),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: history.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = history[index];
                    final date = item.requestedAt ?? item.createdAt;
                    final locale = Localizations.localeOf(context).toString();
                    final dateStr = date == null
                        ? '—'
                        : DateFormat.yMMMd(locale).format(date.toLocal());
                    final statusStr = item.status == 'completed'
                        ? LocaleKeys.completed.tr()
                        : item.status == 'cancelled'
                        ? LocaleKeys.cancelled.tr()
                        : item.status;
                    final showPoints =
                        item.status == 'completed' &&
                        item.pointsAwarded != null &&
                        item.pointsAwarded! > 0;

                    return Card(
                      color: AppColors.whiteColor,
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 8),
                        title: Text(
                          dateStr,
                          style: ThemingTypography.styleBold16(context),
                        ),
                        subtitle: Text(
                          statusStr,
                          style: TextStyle(
                            color: item.status == 'completed'
                                ? AppColors.greenColor
                                : item.status == 'cancelled'
                                ? AppColors.redColor
                                : AppColors.disableDarkColor,
                          ),
                        ),
                        trailing: showPoints
                            ? Text(
                                '+${item.pointsAwarded}${LocaleKeys.points.tr()}',
                                style: ThemingTypography.styleBold16(context)
                                    .copyWith(color: AppColors.greenColor),
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
              failure: (reason, message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    reason.localizedMessage,
                    style: ThemingTypography.styleRegular14(context),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
