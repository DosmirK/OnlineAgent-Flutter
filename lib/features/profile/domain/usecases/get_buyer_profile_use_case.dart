import '../entities/buyer_profile.dart';
import '../repositories/profile_repository.dart';

class GetBuyerProfileUseCase {
  final ProfileRepository repository;

  GetBuyerProfileUseCase(this.repository);

  Future<BuyerProfile> call() {
    return repository.getProfile();
  }
}