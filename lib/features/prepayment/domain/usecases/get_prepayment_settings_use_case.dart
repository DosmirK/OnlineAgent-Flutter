import '../entities/prepayment_settings.dart';
import '../repositories/prepayment_repository.dart';

class GetPrepaymentSettingsUseCase {
  final PrepaymentRepository _repository;

  GetPrepaymentSettingsUseCase(this._repository);

  Future<PrepaymentSettings> call() {
    return _repository.getSettings();
  }
}