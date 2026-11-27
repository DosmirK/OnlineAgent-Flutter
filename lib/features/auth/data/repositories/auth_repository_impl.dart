import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_response_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;
  final TokenStorage _tokenStorage;

  AuthRepositoryImpl(this._dataSource, this._tokenStorage);

  @override
  Future<AuthSession> login({
    required String login,
    required String password,
  }) async {
    try {
      final json = await _dataSource.login(login: login, password: password);

      final model = AuthResponseModel.fromJson(json);

      await _tokenStorage.saveToken(model.accessToken);

      return AuthSession(
        accessToken: model.accessToken,
        tokenType: model.tokenType,
        expiresIn: model.expiresIn,
        user: model.buyer,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw const ApiException(message: 'Не удалось обработать ответ сервера.');
    }
  }
}