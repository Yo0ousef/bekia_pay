import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_current_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/request_pickup_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakePickupsRepo implements PickupsRepo {
  @override
  Future<PickupEntity> requestPickup() async => const PickupEntity(
    id: 'pickup_123',
    userId: 'user_456',
    status: 'pending',
  );

  @override
  Future<PickupEntity?> getCurrentPickup() async => null;

  @override
  Future<List<PickupEntity>> getPickupHistory() async => [];
}

class _TestPickupCubit extends PickupCubit {
  _TestPickupCubit()
    : super(
        requestPickupUseCase: _testUseCase(),
        getCurrentPickupUseCase: GetCurrentPickupUseCase(
          repository: _FakePickupsRepo(),
        ),
      );

  void setTestState(PickupState state) => emit(state);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _TestPickupCubit cubit;

  setUp(() {
    cubit = _TestPickupCubit();
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> pumpButton(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<PickupCubit>.value(
        value: cubit,
        child: const MaterialApp(
          home: Scaffold(
            body: Center(child: RequestPickupButton(label: 'Request pickup')),
          ),
        ),
      ),
    );
  }

  testWidgets('button is disabled while a pickup request is loading', (
    tester,
  ) async {
    cubit.setTestState(const PickupState.loading());
    await pumpButton(tester);

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('pending state keeps the button available', (tester) async {
    await pumpButton(tester);
    cubit.setTestState(
      const PickupState.pending(
        PickupEntity(id: 'pickup_123', userId: 'user_456', status: 'pending'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNotNull);
  });
}

RequestPickupUseCase _testUseCase() =>
    RequestPickupUseCase(repository: _FakePickupsRepo());
