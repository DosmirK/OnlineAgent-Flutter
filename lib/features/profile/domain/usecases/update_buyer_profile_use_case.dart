import '../entities/buyer_profile.dart';
import '../repositories/profile_repository.dart';

class UpdateBuyerProfileUseCase {
  final ProfileRepository repository;

  UpdateBuyerProfileUseCase(this.repository);

  Future<BuyerProfile> call({
    required Map<String, dynamic> data,
  }) {
    return repository.updateProfile(data: data);
  }
}