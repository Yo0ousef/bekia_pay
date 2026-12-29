import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/request_pickup_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PickupView extends StatefulWidget {
  const PickupView({super.key});

  @override
  State<PickupView> createState() => _PickupViewState();
}

class _PickupViewState extends State<PickupView> {
  @override
  void initState() {
    super.initState();
    context.read<PickupCubit>().loadCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.pickup.tr()),
        surfaceTintColor: theme.scaffoldBackgroundColor,
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: BlocBuilder<PickupCubit, PickupState>(
          builder: (context, state) => state.when(
            idle: () => _IdlePickupView(),
            loading: () => const Center(child: CircularProgressIndicator()),
            pending: (pickup) => _PendingPickupView(pickup: pickup),
            failure: (reason, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(reason.localizedMessage, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () =>
                          context.read<PickupCubit>().loadCurrent(),
                      icon: const Icon(Icons.refresh),
                      label: Text(LocaleKeys.retry.tr()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IdlePickupView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_shipping_outlined,
              size: 56,
              color: AppColors.redColor,
            ),
            const SizedBox(height: 16),
            Text(
              LocaleKeys.no_pending_pickup.tr(),
              textAlign: TextAlign.center,
              style: ThemingTypography.styleBold20(context),
            ),
            const SizedBox(height: 20),
            const RequestPickupButton(),
          ],
        ),
      ),
    );
  }
}

class _PendingPickupView extends StatelessWidget {
  const _PendingPickupView({required this.pickup});

  final PickupEntity pickup;

  @override
  Widget build(BuildContext context) {
    final requestedAt = pickup.requestedAt ?? pickup.createdAt;
    final locale = Localizations.localeOf(context).toString();
    final formattedDate = requestedAt == null
        ? '—'
        : DateFormat.yMMMd(locale).format(requestedAt.toLocal());
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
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
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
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
                if (pickup.completedAt != null &&
                    pickup.pointsAwarded != null) ...[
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
        ),
      ],
    );
  }
}
