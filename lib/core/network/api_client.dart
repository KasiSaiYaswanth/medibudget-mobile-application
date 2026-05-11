import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/supabase_config.dart';

/// MediBudget — Centralized API Client
/// Built on Dio with interceptors for auth, logging, and error handling
class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: SupabaseConfig.supabaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(),
      if (kDebugMode) _LoggingInterceptor(),
      _ErrorInterceptor(),
    ]);
  }

  Dio get dio => _dio;

  // ── GET ──
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get(path, queryParameters: queryParameters, options: options);
  }

  // ── POST ──
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.post(path, data: data, queryParameters: queryParameters, options: options);
  }

  // ── PUT ──
  Future<Response> put(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _dio.put(path, data: data, options: options);
  }

  // ── PATCH ──
  Future<Response> patch(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _dio.patch(path, data: data, options: options);
  }

  // ── DELETE ──
  Future<Response> delete(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _dio.delete(path, data: data, options: options);
  }
}

/// Automatically injects Supabase auth token into requests
class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final session = SupabaseConfig.currentSession;
    if (session != null) {
      options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    }
    options.headers['apikey'] = SupabaseConfig.supabaseKey;
    handler.next(options);
  }
}

/// Logs requests and responses in debug mode
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('┌──── API REQUEST ────');
    debugPrint('│ ${options.method} ${options.uri}');
    debugPrint('│ Headers: ${options.headers}');
    if (options.data != null) {
      debugPrint('│ Body: ${options.data}');
    }
    debugPrint('└─────────────────────');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('┌──── API RESPONSE ────');
    debugPrint('│ ${response.statusCode} ${response.requestOptions.uri}');
    debugPrint('│ Data: ${response.data.toString().substring(0, (response.data.toString().length).clamp(0, 500))}');
    debugPrint('└──────────────────────');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('┌──── API ERROR ────');
    debugPrint('│ ${err.response?.statusCode} ${err.requestOptions.uri}');
    debugPrint('│ Message: ${err.message}');
    debugPrint('└───────────────────');
    handler.next(err);
  }
}

/// Centralized error handling interceptor
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final ApiException apiException;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        apiException = ApiException(
          message: 'Connection timed out. Please check your internet.',
          statusCode: 408,
        );
        break;
      case DioExceptionType.connectionError:
        apiException = ApiException(
          message: 'No internet connection.',
          statusCode: 0,
        );
        break;
      case DioExceptionType.badResponse:
        apiException = _handleBadResponse(err.response);
        break;
      default:
        apiException = ApiException(
          message: 'An unexpected error occurred.',
          statusCode: err.response?.statusCode ?? 500,
        );
    }

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: apiException,
        response: err.response,
        type: err.type,
      ),
    );
  }

  ApiException _handleBadResponse(Response? response) {
    final statusCode = response?.statusCode ?? 500;
    final data = response?.data;
    String message = 'Something went wrong';

    if (data is Map<String, dynamic>) {
      message = data['message'] ?? data['error'] ?? data['msg'] ?? message;
    }

    switch (statusCode) {
      case 400:
        return ApiException(message: message, statusCode: 400);
      case 401:
        return ApiException(message: 'Session expired. Please login again.', statusCode: 401);
      case 403:
        return ApiException(message: 'You don\'t have permission for this action.', statusCode: 403);
      case 404:
        return ApiException(message: 'Requested resource not found.', statusCode: 404);
      case 422:
        return ApiException(message: message, statusCode: 422);
      case 429:
        return ApiException(message: 'Too many requests. Please wait a moment.', statusCode: 429);
      case 500:
        return ApiException(message: 'Server error. Please try again later.', statusCode: 500);
      default:
        return ApiException(message: message, statusCode: statusCode);
    }
  }
}

/// Custom API exception
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException({
    required this.message,
    required this.statusCode,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}
