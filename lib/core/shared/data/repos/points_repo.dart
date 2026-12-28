import 'package:bekia_pay/core/shared/logic/api_result.dart';
import 'package:bekia_pay/core/utils/extensions/num_extensions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PointsRepo {
  Future<ApiResult<num>> getPoints() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      return ApiResult.failure("User not logged in");
    }
    try {
      final response = await Supabase.instance.client
          .from("profiles")
          .select("points_balance")
          .eq("id", user.id)
          .maybeSingle()
          .timeout(5.sec);

      if (response == null) {
        return ApiResult.failure("User profile not found");
      }
      final num points = (response["points_balance"] as num?) ?? 0;
      return ApiResult.success(points);
    } catch (exception) {
      return ApiResult.failure(exception.toString());
    }
  }
}
