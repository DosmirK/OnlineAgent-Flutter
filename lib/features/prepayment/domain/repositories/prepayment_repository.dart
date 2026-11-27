import '../entities/prepayment_settings.dart';

abstract class PrepaymentRepository {
  Future<PrepaymentSettings> getSettings();
}