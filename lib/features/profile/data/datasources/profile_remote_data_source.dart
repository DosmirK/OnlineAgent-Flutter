import '../../../../core/network/api_client.dart';
import '../models/buyer_profile_model.dart';
import '../models/profile_location_model.dart';
import '../models/buyer_consignment_model.dart';

class ProfileRemoteDataSource {
  final ApiClient _apiClient;

  ProfileRemoteDataSource(this._apiClient);

  Future<BuyerProfileModel> getProfile() async {
    final response = await _apiClient.dio.get('/profile/');

    return BuyerProfileModel.fromJson(
      Map<String, dynamic>.from(response.data),
    );
  }

  Future<BuyerProfileModel> updateProfile({
    required Map<String, dynamic> data,
  }) async {
    final response = await _apiClient.dio.patch(
      '/profile/',
      data: data,
    );

    return BuyerProfileModel.fromJson(
      Map<String, dynamic>.from(response.data),
    );
  }

  Future<List<ProfileLocationModel>> getCities() async {
    final response = await _apiClient.dio.get('/profile/cities');

    final data = response.data['cities'] as List;

    return data
        .map(
          (item) => ProfileLocationModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<List<ProfileLocationModel>> getDistricts(
    int cityId,
  ) async {
    final response = await _apiClient.dio.get(
      '/profile/cities/$cityId/districts',
    );

    final data = response.data['districts'] as List;

    return data
        .map(
          (item) => ProfileLocationModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<List<BuyerConsignmentModel>> getConsignments() async {
    final response = await _apiClient.dio.get('/profile/consignment');

    final data = response.data['consignments'] as List;

    return data
        .map(
          (item) => BuyerConsignmentModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

}