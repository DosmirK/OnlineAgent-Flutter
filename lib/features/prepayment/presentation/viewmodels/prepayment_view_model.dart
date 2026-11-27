import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/prepayment_settings.dart';
import '../../domain/usecases/get_prepayment_settings_use_case.dart';

class PrepaymentViewModel extends ChangeNotifier {
  final GetPrepaymentSettingsUseCase _getSettingsUseCase;

  PrepaymentViewModel(this._getSettingsUseCase);

  bool _isLoading = false;
  String? _errorMessage;
  PrepaymentSettings? _settings;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PrepaymentSettings? get settings => _settings;

  Future<PrepaymentSettings?> loadSettings() async {
    if (_isLoading) return null;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _settings = await _getSettingsUseCase();
      return _settings;
    } on DioException catch (e) {
      final data = e.response?.data;

      _errorMessage = data is Map
          ? data['detail']?.toString() ?? 'Не удалось загрузить настройки'
          : 'Не удалось подключиться к серверу';

      return null;
    } catch (e) {
      _errorMessage = 'Ошибка загрузки настроек предоплаты: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}