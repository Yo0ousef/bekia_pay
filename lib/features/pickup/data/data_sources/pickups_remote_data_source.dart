import 'package:bekia_pay/features/pickup/data/models/pickup_model.dart';
import 'package:bekia_pay/core/services/database_service/database_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class PickupsRemoteDataSource {
  Future<PickupModel> requestPickup();
  Future<PickupModel?> getCurrentPickup();
  Future<List<PickupModel>> getPickupHistory();
}

class PickupsRemoteDataSourceImpl implements PickupsRemoteDataSource {
  final SupabaseClient supabaseClient;
  final DatabaseClient databaseClient;

  const PickupsRemoteDataSourceImpl({
    required this.supabaseClient,
    required this.databaseClient,
  });

  @override
  Future<PickupModel> requestPickup() async {
    if (supabaseClient.auth.currentUser == null) {
      throw const PostgrestException(message: 'Session expired', code: '28000');
    }

    final response = await supabaseClient.rpc('request_pickup');

    if (response is Map) {
      return PickupModel.fromJson(Map<String, dynamic>.from(response));
    } else if (response is List &&
        response.isNotEmpty &&
        response.first is Map) {
      return PickupModel.fromJson(Map<String, dynamic>.from(response.first));
    } else {
      throw const FormatException(
        'request_pickup did not return a valid row map',
      );
    }
  }

  @override
  Future<PickupModel?> getCurrentPickup() async {
    final user = supabaseClient.auth.currentUser;
    if (user == null) {
      throw const PostgrestException(message: 'Session expired', code: '28000');
    }
    final rows = await databaseClient.getData(
      table: 'pickups',
      selectQuery: 'id,user_id,status,requested_at,completed_at,points_awarded',
      queryParams: {'user_id': user.id, 'status': 'pending'},
      orderBy: 'requested_at',
      ascending: false,
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PickupModel.fromJson(rows.first);
  }

  @override
  Future<List<PickupModel>> getPickupHistory() async {
    final user = supabaseClient.auth.currentUser;
    if (user == null) {
      throw const PostgrestException(message: 'Session expired', code: '28000');
    }

    final response = await supabaseClient
        .from('pickups')
        .select('id,user_id,status,requested_at,completed_at,points_awarded')
        .eq('user_id', user.id)
        .neq('status', 'pending')
        .order('requested_at', ascending: false)
        .limit(50);

    return (response as List)
        .map((json) => PickupModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
}
