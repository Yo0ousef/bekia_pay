import 'package:bekia_pay/features/options/data/data_sources/options_remote_data_source.dart';
import 'package:bekia_pay/features/options/data/models/customer_address_model.dart';
import 'package:bekia_pay/features/options/data/models/user_model.dart';
import 'package:bekia_pay/features/options/domain/entities/customer_address_entity.dart';
import 'package:bekia_pay/features/options/domain/entities/user_entity.dart';
import 'package:bekia_pay/features/options/domain/repos/options_repo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OptionsRepoImpl implements OptionsRepo {
  final OptionsRemoteDataSource _remoteDataSource;
  final SupabaseClient _supabaseClient;

  const OptionsRepoImpl(this._remoteDataSource, this._supabaseClient);

  @override
  Future<UserEntity> getUserProfile() async {
    final json = await _remoteDataSource.getUserProfile();
    return UserModel.fromJson(json).toEntity();
  }

  @override
  Future<void> updateUserProfile(UserEntity user) {
    final model = UserModel.fromEntity(user);
    return _remoteDataSource.updateUserProfile(
      userId: model.id,
      profile: model.toProfileUpdateJson(),
    );
  }

  @override
  Future<CustomerAddressEntity?> getCustomerAddress() async {
    final json = await _remoteDataSource.getCustomerAddress();
    if (json == null) return null;
    return CustomerAddressModel.fromJson(json).toEntity();
  }

  @override
  Future<void> saveCustomerAddress(CustomerAddressEntity address) {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) throw StateError('Not authenticated');
    return _remoteDataSource.saveCustomerAddress(
      userId: userId,
      address: CustomerAddressModel.fromEntity(address).toJson(userId: userId),
    );
  }

  @override
  Future<void> signOut() async {
    ///TODO : what was this for
    // await Prefs.clear();
    await _remoteDataSource.signOut();
  }
}
