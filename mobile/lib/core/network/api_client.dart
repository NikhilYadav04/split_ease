import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' as getx;
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/app_constants.dart';
import '../utils/app_routes.dart';
import 'api_exception.dart';
import 'auth_service.dart';

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  late final Dio _dio;

  /// Exposes the raw Dio instance only when absolutely needed (e.g. file uploads).
  Dio get dio => _dio;

  void init() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    // Auth interceptor — injects Bearer token, handles 401 refresh
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await AuthService.instance.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            final token = await AuthService.instance.getAccessToken();
            error.requestOptions.headers['Authorization'] = 'Bearer $token';
            try {
              final retried = await _dio.fetch(error.requestOptions);
              return handler.resolve(retried);
            } catch (e) {
              return handler.next(error);
            }
          } else {
            // Refresh failed — force logout
            await AuthService.instance.clearAll();
            getx.Get.offAllNamed(AppRoutes.login);
            return handler.next(error);
          }
        }
        return handler.next(error);
      },
    ));

    // Pretty logger in debug mode only
    if (kDebugMode) {
      _dio.interceptors.add(PrettyDioLogger(
        requestHeader: false,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ));
    }
  }

  // ── Typed HTTP wrappers ──────────────────────────────────────────────────────
  // Each method catches DioException and converts it to ApiException so
  // callers never need to import Dio directly.

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final res = await _dio.get(path, queryParameters: queryParameters);
      return res.data;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
  }) async {
    try {
      final res = await _dio.post(path, data: data);
      return res.data;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<dynamic> put(
    String path, {
    dynamic data,
  }) async {
    try {
      final res = await _dio.put(path, data: data);
      return res.data;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final res = await _dio.delete(path);
      return res.data;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  // ── Token refresh ────────────────────────────────────────────────────────────

  Future<bool> _refreshToken() async {
    try {
      final refresh = await AuthService.instance.getRefreshToken();
      if (refresh == null) return false;

      // Use a bare Dio (no interceptors) to avoid infinite retry loops
      final res = await Dio().post(
        '${AppConstants.baseUrl}/auth/refresh',
        data: {'refreshToken': refresh},
      );

      final body = res.data['data'] as Map<String, dynamic>? ?? {};
      final newAccess = body['accessToken'] as String?;
      final newRefresh = body['refreshToken'] as String?;
      if (newAccess == null) return false;

      await AuthService.instance.saveTokens(
        accessToken: newAccess,
        refreshToken: newRefresh ?? refresh,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Error mapping ────────────────────────────────────────────────────────────

  ApiException _toApiException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const ApiException(
        message: 'No internet connection. Please check your network.',
        isNetworkError: true,
      );
    }

    final statusCode = e.response?.statusCode;
    final body = e.response?.data;

    // Backend sends { message: '...' } on errors
    String message = 'Something went wrong. Please try again.';
    if (body is Map && body['message'] != null) {
      message = body['message'].toString();
    }

    return ApiException(statusCode: statusCode, message: message);
  }
}
