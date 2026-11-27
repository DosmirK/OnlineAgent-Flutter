import '../entities/buyer_consignment.dart';
import '../repositories/profile_repository.dart';

class GetBuyerConsignmentsUseCase {
  final ProfileRepository repository;

  GetBuyerConsignmentsUseCase(this.repository);

  Future<List<BuyerConsignment>> call() {
    return repository.getConsignments();
  }
}