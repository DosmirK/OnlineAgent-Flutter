import '../../../../core/network/api_client.dart';
import '../../domain/entities/prepayment_settings.dart';

class PrepaymentRemoteDataSource {
  final ApiClient _apiClient;

  PrepaymentRemoteDataSource(this._apiClient);

  Future<PrepaymentSettings> getSettings() async {
    final response = await _apiClient.dio.get('/prepayment/');

    if (response.data is! Map) {
      throw const FormatException(
        'Некорректный формат настроек предоплаты',
      );
    }

    return PrepaymentSettings.fromJson(
      Map<String, dynamic>.from(response.data),
    );
  }
}