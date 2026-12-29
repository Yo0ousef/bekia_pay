import 'package:bekia_pay/core/utils/translations/codegen_loader.g.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/request_pickup_button.dart';
import 'package:easy_localization/easy_localization.dart';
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
}

class _TestPickupCubit extends PickupCubit {
  _TestPickupCubit()
    : super(requestPickupUseCase: RequestPickupUseCase(repository: _FakePickupsRepo()));

  void setTestState(PickupState state) => emit(state);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _TestPickupCubit cubit;

  setUpAll(EasyLocalization.ensureInitialized);

  setUp(() {
    cubit = _TestPickupCubit();
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> pumpButton(WidgetTester tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        path: 'assets/translations',
        assetLoader: const CodegenLoader(),
        fallbackLocale: const Locale('en'),
        child: BlocProvider<PickupCubit>.value(
          value: cubit,
          child: const MaterialApp(
            home: Scaffold(
              body: Center(
                child: RequestPickupButton(label: 'Request pickup'),
              ),
            ),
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

  testWidgets('success state shows the pickup confirmation', (tester) async {
    await pumpButton(tester);
    cubit.setTestState(
      const PickupState.success(
        PickupEntity(id: 'pickup_123', userId: 'user_456', status: 'pending'),
      ),
    );
    await tester.pump();

    expect(find.text('Pickup request submitted successfully!'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNotNull);
  });
}
