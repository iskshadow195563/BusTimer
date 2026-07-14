import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../error/api_exception.dart';

class ApiService {
  ApiService({required String baseUrl})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 25),
          sendTimeout: const Duration(seconds: 10),
          responseType: ResponseType.json,
          headers: const {
            'Accept': 'application/json',
            'User-Agent': 'BusTimer/1.0 (Hong Kong public transport client)',
          },
        ),
      );

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(String path) async {
    final response = await _getWithRetry<dynamic>(path);
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ApiException(ApiExceptionType.invalidResponse, '伺服器回應格式不正確');
    }
    return data;
  }

  Future<String> getText(String path) async {
    final response = await _getWithRetry<String>(
      path,
      options: Options(responseType: ResponseType.plain),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw const ApiException(ApiExceptionType.invalidResponse, '伺服器傳回空白資料');
    }
    return data;
  }

  Future<Response<T>> _getWithRetry<T>(String path, {Options? options}) async {
    Object? lastError;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        return await _dio.get<T>(path, options: options);
      } catch (error) {
        lastError = error;
        if (!_shouldRetry(error) || attempt == 2) {
          throw _mapError(error);
        }
        await Future<void>.delayed(Duration(milliseconds: 300 * (attempt + 1)));
      }
    }
    throw _mapError(lastError ?? StateError('Unknown request failure'));
  }

  bool _shouldRetry(Object error) {
    if (error is DioException) {
      final code = error.response?.statusCode;
      return error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError ||
          code == 429 ||
          (code != null && code >= 500);
    }
    return error is SocketException || error is TimeoutException;
  }

  ApiException _mapError(Object error) {
    if (error is DioException) {
      final code = error.response?.statusCode;
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return const ApiException(ApiExceptionType.timeout, '連線逾時，請稍後再試');
      }
      if (error.type == DioExceptionType.connectionError ||
          error.error is SocketException) {
        return const ApiException(ApiExceptionType.offline, '目前沒有網絡連線');
      }
      if (code != null && code >= 500) {
        return ApiException(
          ApiExceptionType.server,
          '巴士資料服務暫時不可用',
          statusCode: code,
        );
      }
      return ApiException(
        ApiExceptionType.invalidResponse,
        '無法讀取巴士資料',
        statusCode: code,
      );
    }
    if (error is SocketException) {
      return const ApiException(ApiExceptionType.offline, '目前沒有網絡連線');
    }
    if (error is TimeoutException) {
      return const ApiException(ApiExceptionType.timeout, '連線逾時，請稍後再試');
    }
    return const ApiException(ApiExceptionType.unknown, '發生未預期的錯誤');
  }
}
