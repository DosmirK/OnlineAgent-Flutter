import 'package:dio/dio.dart';
import '../../domain/entities/buyer_consignment.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/buyer_profile.dart';
import '../../domain/entities/profile_location.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;

  ProfileRepositoryImpl(this._remoteDataSource);

  @override
  Future<BuyerProfile> getProfile() async {
    try {
      final result = await _remoteDataSource.getProfile();
      return result.toEntity();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw ApiException(
        message: 'Не удалось обработать ответ сервера.',
      );
    }
  }

  @override
  Future<BuyerProfile> updateProfile({
    required Map<String, dynamic> data,
  }) async {
    try {
      final result = await _remoteDataSource.updateProfile(
        data: data,
      );

      return result.toEntity();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw ApiException(
        message: 'Не удалось обработать ответ сервера.',
      );
    }
  }

  @override
  Future<List<ProfileLocation>> getCities() async {
    try {
      final result = await _remoteDataSource.getCities();

      return result.map((item) => item.toEntity()).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw ApiException(
        message: 'Не удалось обработать ответ сервера.',
      );
    }
  }

  @override
  Future<List<ProfileLocation>> getDistricts(
    int cityId,
  ) async {
    try {
      final result = await _remoteDataSource.getDistricts(cityId);

      return result.map((item) => item.toEntity()).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException(
        message: "Сервер вернул данные в неверном формате.",
      );
    } on TypeError {
      throw ApiException(
        message: 'Не удалось обработать ответ сервера.',
      );
    }
  }

  @override
  Future<List<BuyerConsignment>> getConsignments() async {
    try {
      final result = await _remoteDataSource.getConsignments();

      return result.map((item) => item.toEntity()).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw ApiException(
        message: 'Не удалось обработать ответ сервера.',
      );
    }
  }

}