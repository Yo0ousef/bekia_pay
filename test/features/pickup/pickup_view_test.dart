import 'package:bekia_pay/core/utils/translations/codegen_loader.g.dart';
import 'package:bekia_pay/core/utils/translations/locale_keys_g.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_entity.dart';
import 'package:bekia_pay/features/pickup/domain/entities/pickup_failure_reason.dart';
import 'package:bekia_pay/features/pickup/domain/repos/pickups_repo.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_current_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/get_pickup_history_use_case.dart';
import 'package:bekia_pay/features/pickup/domain/use_cases/request_pickup_use_case.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/cubits/pickup_history_cubit.dart';
import 'package:bekia_pay/features/pickup/presentation/views/pickup_view.dart';
import 'package:bekia_pay/features/pickup/presentation/views/widgets/request_pickup_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePickupsRepo implements PickupsRepo {
  PickupEntity? currentPickup;
  List<PickupEntity> history = [];
  Object? currentErrorToThrow;
  Object? historyErrorToThrow;

  @override
  Future<PickupEntity> requestPickup() async => _pickup;

  @override
  Future<PickupEntity?> getCurrentPickup() async {
    if (currentErrorToThrow != null) throw currentErrorToThrow!;
    return currentPickup;
  }

  @override
  Future<List<PickupEntity>> getPickupHistory() async {
    if (historyErrorToThrow != null) throw historyErrorToThrow!;
    return history;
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

class _TestPickupHistoryCubit extends PickupHistoryCubit {
  _TestPickupHistoryCubit(this.repository)
    : super(
        getPickupHistoryUseCase: GetPickupHistoryUseCase(
          repository: repository,
        ),
      );

  final _FakePickupsRepo repository;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakePickupsRepo repo;
  late _TestPickupCubit cubit;
  late _TestPickupHistoryCubit historyCubit;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    repo = _FakePickupsRepo();
    cubit = _TestPickupCubit(repo);
    historyCubit = _TestPickupHistoryCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
    await historyCubit.close();
  });

  Future<void> pumpView(WidgetTester tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        path: 'assets/translations',
        assetLoader: const CodegenLoader(),
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        saveLocale: false,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<PickupCubit>.value(value: cubit),
            BlocProvider<PickupHistoryCubit>.value(value: historyCubit),
          ],
          child: Builder(
            builder: (context) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: const PickupView(),
            ),
          ),
        ),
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
    repo.currentPickup = PickupEntity(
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
    repo.currentErrorToThrow = StateError('internal database details');
    await pumpView(tester);

    expect(
      find.text(PickupFailureReason.unknown.localizedMessage),
      findsOneWidget,
    );
    expect(find.textContaining('internal database details'), findsNothing);
  });

  testWidgets('shows empty history message when history is empty', (
    tester,
  ) async {
    repo.history = [];
    historyCubit.fetchHistory();
    await pumpView(tester);

    expect(find.text(LocaleKeys.no_pickup_history.tr()), findsOneWidget);
  });

  testWidgets('shows history rows with status and points when history exists', (
    tester,
  ) async {
    repo.history = [
      PickupEntity(
        id: 'h1',
        userId: 'user-1',
        status: 'completed',
        requestedAt: DateTime.utc(2026, 12, 20),
        completedAt: DateTime.utc(2026, 12, 21),
        pointsAwarded: 50,
      ),
      PickupEntity(
        id: 'h2',
        userId: 'user-1',
        status: 'cancelled',
        requestedAt: DateTime.utc(2026, 12, 10),
      ),
    ];
    historyCubit.fetchHistory();
    await pumpView(tester);

    expect(find.text(LocaleKeys.completed.tr()), findsOneWidget);
    expect(find.text(LocaleKeys.cancelled.tr()), findsOneWidget);
    expect(find.text('+50${LocaleKeys.points.tr()}'), findsOneWidget);
  });
}
