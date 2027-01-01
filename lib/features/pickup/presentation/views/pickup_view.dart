import 'package:bekia_pay/app/dependency_injection/dependency_injection.dart';
import 'package:bekia_pay/core/shared/logic/cubits/points/points_cubit/points_cubit.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/idle_pickup_view.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/pending_pickup_view.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/pickup_history_section.dart';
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
    DependencyInjection.getIt<PointsCubit>().getPoints();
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<PickupCubit, PickupState>(
                builder: (context, state) => state.when(
                  idle: () => IdlePickupView(),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  pending: (pickup) => PendingPickupView(pickup: pickup),
                  failure: (reason, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            reason.localizedMessage,
                            textAlign: TextAlign.center,
                          ),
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
              24.vGap,
              const PickupHistorySection(),
            ],
          ),
        ),
      ),
    );
  }
}
