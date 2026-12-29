import 'package:bekia_pay/features/pickup/data/models/pickup_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class PickupsRemoteDataSource {
  Future<PickupModel> requestPickup();
}

class PickupsRemoteDataSourceImpl implements PickupsRemoteDataSource {
  final SupabaseClient supabaseClient;

  const PickupsRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<PickupModel> requestPickup() async {
    if (supabaseClient.auth.currentUser == null) {
      throw const PostgrestException(message: 'Session expired', code: '28000');
    }

    final response = await supabaseClient.rpc('request_pickup');

    if (response is Map) {
      return PickupModel.fromJson(Map<String, dynamic>.from(response));
    } else if (response is List && response.isNotEmpty && response.first is Map) {
      return PickupModel.fromJson(Map<String, dynamic>.from(response.first));
    } else {
      throw const FormatException('request_pickup did not return a valid row map');
    }
  }
}
