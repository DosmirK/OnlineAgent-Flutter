import '../entities/profile_location.dart';
import '../repositories/profile_repository.dart';

class GetProfileCitiesUseCase {
  final ProfileRepository repository;

  GetProfileCitiesUseCase(this.repository);

  Future<List<ProfileLocation>> call() {
    return repository.getCities();
  }
}