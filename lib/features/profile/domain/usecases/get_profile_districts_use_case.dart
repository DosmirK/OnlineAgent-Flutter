import '../entities/profile_location.dart';
import '../repositories/profile_repository.dart';

class GetProfileDistrictsUseCase {
  final ProfileRepository repository;

  GetProfileDistrictsUseCase(this.repository);

  Future<List<ProfileLocation>> call(int cityId) {
    return repository.getDistricts(cityId);
  }
}