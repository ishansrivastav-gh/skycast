import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skycast/core/errors/exceptions.dart';

/// Single shared HTTP client.
final dioProvider = Provider<Dio>((ref) => buildDio());

/// Builds the single [Dio] instance shared by all remote data sources.
Dio buildDio() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }
  return dio;
}

/// Maps a [DioException] to our own data-layer exceptions.
Exception mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.badResponse:
      final data = e.response?.data;
      final reason = data is Map && data['reason'] is String
          ? data['reason'] as String
          : null;
      return ServerException(
        statusCode: e.response?.statusCode,
        message: reason ?? 'Bad response from server',
      );
    case DioExceptionType.unknown:
      if (e.error is SocketException) return const NetworkException();
      return ServerException(message: e.message ?? 'Unknown error');
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    default:
      return ServerException(message: e.message ?? 'Request failed');
  }
}
