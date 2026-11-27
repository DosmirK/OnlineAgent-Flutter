import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException({required this.message, this.statusCode});

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;

    final message = switch (statusCode) {
      401 => 'Неверные учётные данные.',
      403 => 'Доступ запрещён.',
      404 => 'Ресурс не найден.',
      422 => 'Проверьте правильность введённых данных.',
      _
          when error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.sendTimeout =>
        'Превышено время ожидания сервера.',
      _ when error.response == null => 'Не удалось подключиться к серверу.',
      _ => 'Ошибка сервера. Попробуйте позже.',
    };

    return ApiException(message: message, statusCode: statusCode);
  }

  @override
  String toString() => message;
}