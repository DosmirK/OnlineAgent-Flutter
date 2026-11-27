import 'package:flutter/foundation.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_use_case.dart';

enum LoginStatus { initial, loading, success, error }

class LoginViewModel extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final TokenStorage _tokenStorage;

  LoginViewModel(
    this._loginUseCase,
    this._tokenStorage,
  );

  LoginStatus _status = LoginStatus.initial;
  LoginStatus get status => _status;

  User? _user;
  User? get user => _user;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == LoginStatus.loading;

  Future<bool> login({
    required String login,
    required String password,
  }) async {
    if (isLoading) return false;

    _status = LoginStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await _loginUseCase(
        login: login,
        password: password,
      );

      await _tokenStorage.saveBuyerTg(session.user.tgId);

      _user = session.user;
      _status = LoginStatus.success;

      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _status = LoginStatus.error;
      return false;
    } catch (_) {
      _errorMessage = 'Произошла непредвиденная ошибка.';
      _status = LoginStatus.error;
      return false;
    } finally {
      notifyListeners();
    }
  }
}