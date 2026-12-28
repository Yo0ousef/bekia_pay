import 'package:bekia_pay/core/shared/data/repos/points_repo.dart';
import 'package:bekia_pay/core/shared/logic/api_result.dart';
import 'package:bekia_pay/core/shared/logic/cubits/points/points_cubit/points_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePointsRepo implements PointsRepo {
  num pointsToReturn = 100;
  bool shouldFail = false;

  @override
  Future<ApiResult<num>> getPoints() async {
    if (shouldFail) {
      return const ApiResult.failure("Error fetching points");
    }
    return ApiResult.success(pointsToReturn);
  }
}

void main() {
  late FakePointsRepo fakeRepo;
  late PointsCubit pointsCubit;

  setUp(() {
    fakeRepo = FakePointsRepo();
    pointsCubit = PointsCubit(fakeRepo);
  });

  tearDown(() {
    pointsCubit.close();
  });

  test('initial state is loading and fetches points successfully', () async {
    await Future.delayed(Duration.zero);
    pointsCubit.state.when(
      loading: () => fail('Should be success'),
      success: (points) => expect(points, equals(100)),
      failure: (msg) => fail('Should be success'),
    );
  });

  test('clearPoints resets state to loading', () async {
    await Future.delayed(Duration.zero);
    pointsCubit.clearPoints();
    pointsCubit.state.when(
      loading: () => expect(true, isTrue),
      success: (_) => fail('Should be loading after clearPoints'),
      failure: (_) => fail('Should be loading after clearPoints'),
    );
  });

  test('getPoints updates state after clearPoints', () async {
    await Future.delayed(Duration.zero);
    pointsCubit.clearPoints();
    fakeRepo.pointsToReturn = 250;
    await pointsCubit.getPoints();

    pointsCubit.state.when(
      loading: () => fail('Should be success'),
      success: (points) => expect(points, equals(250)),
      failure: (msg) => fail('Should be success'),
    );
  });
}
