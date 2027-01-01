import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_current_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/pickup_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakePickupsRepo implements PickupsRepo {
  @override
  Future<PickupEntity> requestPickup() async => _pickup;

  @override
  Future<PickupEntity?> getCurrentPickup() async => null;

  @override
  Future<List<PickupEntity>> getPickupHistory() async => [];
}

const _pickup = PickupEntity(
  id: 'pickup-1',
  userId: 'user-1',
  status: 'pending',
);

class _TestPickupCubit extends PickupCubit {
  _TestPickupCubit()
    : super(
        requestPickupUseCase: RequestPickupUseCase(
          repository: _FakePickupsRepo(),
        ),
        getCurrentPickupUseCase: GetCurrentPickupUseCase(
          repository: _FakePickupsRepo(),
        ),
      );

  void setTestState(PickupState state) => emit(state);
}

void main() {
  late _TestPickupCubit cubit;

  setUp(() => cubit = _TestPickupCubit());
  tearDown(() async => cubit.close());

  Future<void> pumpCard(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<PickupCubit>.value(
        value: cubit,
        child: const MaterialApp(home: Scaffold(body: PickupCard())),
      ),
    );
  }

  testWidgets('shows the request prompt when there is no pending pickup', (
    tester,
  ) async {
    await pumpCard(tester);

    expect(find.text(LocaleKeys.request_a_pickup.tr()), findsOneWidget);
  });

  testWidgets('shows pending pickup details when one exists', (tester) async {
    cubit.setTestState(const PickupState.pending(_pickup));
    await pumpCard(tester);

    expect(find.text(LocaleKeys.pending_pickup.tr()), findsOneWidget);
  });
}
