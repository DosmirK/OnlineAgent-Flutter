import '../entities/buyer_profile.dart';
import '../entities/profile_location.dart';
import '../entities/buyer_consignment.dart';

abstract class ProfileRepository {
  Future<BuyerProfile> getProfile();

  Future<BuyerProfile> updateProfile({
    required Map<String, dynamic> data,
  });

  Future<List<ProfileLocation>> getCities();

  Future<List<ProfileLocation>> getDistricts(int cityId);

  Future<List<BuyerConsignment>> getConsignments();

}