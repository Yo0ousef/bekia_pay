import 'package:bekia_pay/app/theming/app_colors.dart';
import 'package:bekia_pay/app/theming/theming_typography.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/request_pickup_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class IdlePickupView extends StatelessWidget {
  const IdlePickupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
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
