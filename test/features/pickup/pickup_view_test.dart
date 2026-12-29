import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_current_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/views/pickup_view.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/request_pickup_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakePickupsRepo implements PickupsRepo {
  PickupEntity? currentPickup;
  Object? errorToThrow;

  @override
  Future<PickupEntity> requestPickup() async => _pickup;

  @override
  Future<PickupEntity?> getCurrentPickup() async {
    if (errorToThrow != null) throw errorToThrow!;
    return currentPickup;
  }
}

const _pickup = PickupEntity(
  id: 'pickup-1',
  userId: 'user-1',
  status: 'pending',
);

class _TestPickupCubit extends PickupCubit {
  _TestPickupCubit(this.repository)
    : super(
        requestPickupUseCase: RequestPickupUseCase(repository: repository),
        getCurrentPickupUseCase: GetCurrentPickupUseCase(
          repository: repository,
        ),
      );

  final _FakePickupsRepo repository;
}

void main() {
  late _TestPickupCubit cubit;

  setUp(() => cubit = _TestPickupCubit(_FakePickupsRepo()));
  tearDown(() async => cubit.close());

  Future<void> pumpView(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<PickupCubit>.value(
        value: cubit,
        child: const MaterialApp(home: PickupView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('idle state offers a pickup request', (tester) async {
    await pumpView(tester);

    expect(find.text(LocaleKeys.no_pending_pickup.tr()), findsOneWidget);
    expect(find.byType(RequestPickupButton), findsOneWidget);
  });

  testWidgets('pending state shows its status and requested date label', (
    tester,
  ) async {
    cubit.repository.currentPickup = PickupEntity(
      id: 'pickup-1',
      userId: 'user-1',
      status: 'pending',
      completedAt: DateTime.utc(2026, 12, 28),
      pointsAwarded: 12,
    );
    await pumpView(tester);

    expect(
      find.text('${LocaleKeys.status.tr()}: ${LocaleKeys.pending_pickup.tr()}'),
      findsOneWidget,
    );
    expect(find.text(LocaleKeys.requested_on.tr()), findsOneWidget);
    expect(find.text('${LocaleKeys.points_awarded.tr()}: 12'), findsOneWidget);
  });

  testWidgets('failure state shows a friendly message instead of raw error', (
    tester,
  ) async {
    cubit.repository.errorToThrow = StateError('internal database details');
    await pumpView(tester);

    expect(
      find.text(PickupFailureReason.unknown.localizedMessage),
      findsOneWidget,
    );
    expect(find.textContaining('internal database details'), findsNothing);
  });
}
