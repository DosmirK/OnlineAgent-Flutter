import '../../domain/entities/prepayment_settings.dart';
import '../../domain/repositories/prepayment_repository.dart';
import '../datasources/prepayment_remote_data_source.dart';

class PrepaymentRepositoryImpl implements PrepaymentRepository {
  final PrepaymentRemoteDataSource _dataSource;

  PrepaymentRepositoryImpl(this._dataSource);

  @override
  Future<PrepaymentSettings> getSettings() {
    return _dataSource.getSettings();
  }
}