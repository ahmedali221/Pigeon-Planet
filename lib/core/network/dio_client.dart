import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../error/exceptions.dart';
import '../locale/locale_service.dart';
import 'backend_message_translations.dart';
import 'token_storage.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class DioClient {
  final TokenStorage _tokenStorage;
  late final Dio _dio;

  // Prevents concurrent refresh attempts
  bool _isRefreshing = false;
  final List<Completer<void>> _refreshQueue = [];

  // Stream for signalling logout to the app
  final StreamController<void> _unauthorizedController =
      StreamController<void>.broadcast();
  Stream<void> get onUnauthorized => _unauthorizedController.stream;

  /// Fires when a read-only guest session hits an account-only action
  /// (backend 403 with code `guest_restricted`); the app root listens and
  /// offers sign-up / log-in.
  final StreamController<void> _guestRestrictedController =
      StreamController<void>.broadcast();
  Stream<void> get onGuestRestricted => _guestRestrictedController.stream;

  DioClient(this._tokenStorage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: false,
        error: true,
        logPrint: (o) => dev.log(o.toString(), name: 'DIO'),
      ),
    );
  }

  Dio get dio => _dio;

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['Accept-Language'] = LocaleService.isArabic ? 'ar' : 'en';
    final skipAuth =
        options.extra['skipAuth'] == true ||
        _isAuthEndpoint(options.path) ||
        options.path == ApiConstants.tokenRefresh;
    if (skipAuth) {
      options.headers.remove('Authorization');
      handler.next(options);
      return;
    }

    final token = await _tokenStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (error.response?.statusCode == 401) {
      if (_isAuthEndpoint(error.requestOptions.path)) {
        handler.reject(_mapError(error));
        return;
      }

      // Avoid intercepting the refresh call itself
      if (error.requestOptions.path == ApiConstants.tokenRefresh) {
        await _tokenStorage.clearTokens();
        _unauthorizedController.add(null);
        handler.next(_mapError(error));
        return;
      }

      if (_isRefreshing) {
        // Queue this request until refresh completes
        final completer = Completer<void>();
        _refreshQueue.add(completer);
        await completer.future;
        // Retry with new token
        final retried = await _retry(error.requestOptions);
        handler.resolve(retried);
        return;
      }

      final refreshed = await _refreshTokens(onFailure: error);
      if (refreshed) {
        final retried = await _retry(error.requestOptions);
        handler.resolve(retried);
      } else {
        handler.next(_mapError(error));
      }
      return;
    }

    if (_isGuestRestricted(error)) {
      _guestRestrictedController.add(null);
    }
    handler.reject(_mapError(error));
  }

  static bool _isGuestRestricted(DioException error) {
    if (error.response?.statusCode != 403) return false;
    final data = error.response?.data;
    return data is Map && data['code'] == 'guest_restricted';
  }

  /// Runs the token-refresh flow, sharing the same `_isRefreshing`/
  /// `_refreshQueue` guard the 401 interceptor above uses, so a REST call
  /// failing with 401 and e.g. the notification socket needing a fresh
  /// token at the same moment never race each other. [onFailure], if
  /// given, is the error queued callers are rejected with.
  Future<bool> _refreshTokens({Object? onFailure}) async {
    _isRefreshing = true;
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) {
        throw const UnauthorizedException(
          'انتهت صلاحية الجلسة، الرجاء تسجيل الدخول مرة أخرى',
          'Your session has expired, please log in again',
        );
      }

      final response = await _dio.post(
        ApiConstants.tokenRefresh,
        data: {'refresh': refreshToken},
        options: Options(extra: {'skipAuth': true}),
      );

      final newAccess = response.data['access'] as String;
      final newRefresh = response.data['refresh'] as String? ?? refreshToken;
      await _tokenStorage.saveTokens(access: newAccess, refresh: newRefresh);

      for (final c in _refreshQueue) {
        c.complete();
      }
      _refreshQueue.clear();
      return true;
    } catch (e) {
      for (final c in _refreshQueue) {
        c.completeError(onFailure ?? e);
      }
      _refreshQueue.clear();
      await _tokenStorage.clearTokens();
      _unauthorizedController.add(null);
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  /// Returns a valid access token, refreshing first if [forceRefresh] is
  /// true or none is stored. Used by [NotificationSocketService] to get a
  /// fresh token before (re)connecting, without duplicating the refresh
  /// logic already in [_onError].
  Future<String?> ensureFreshAccessToken({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final current = await _tokenStorage.getAccessToken();
      if (current != null) return current;
    }

    if (_isRefreshing) {
      final completer = Completer<void>();
      _refreshQueue.add(completer);
      try {
        await completer.future;
      } catch (_) {
        return null;
      }
      return _tokenStorage.getAccessToken();
    }

    final refreshed = await _refreshTokens();
    return refreshed ? _tokenStorage.getAccessToken() : null;
  }

  Future<Response> _retry(RequestOptions options) {
    final token = _tokenStorage.getAccessToken();
    return token.then((t) {
      return _dio.request(
        options.path,
        data: options.data,
        queryParameters: options.queryParameters,
        options: Options(
          method: options.method,
          headers: {
            ...options.headers,
            if (t != null) 'Authorization': 'Bearer $t',
          },
        ),
      );
    });
  }

  bool _isAuthEndpoint(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return normalized == ApiConstants.login ||
        normalized == ApiConstants.registerCustomer ||
        normalized == ApiConstants.registerSeller;
  }

  static bool _looksLikeHtml(String data) {
    final start = data.trimLeft();
    return start.startsWith('<!DOCTYPE') ||
        start.startsWith('<!doctype') ||
        start.startsWith('<html') ||
        start.startsWith('<HTML');
  }

  /// Calls that force `responseType: ResponseType.bytes` (PDF downloads)
  /// skip Dio's normal body decoding on error responses too, so a JSON error
  /// body like `{"detail": "..."}` arrives here as a raw UTF-8 `List<int>`
  /// instead of a decoded `Map`/`String`. Decode it back before the
  /// Map/List/String branches below, or each byte gets treated as its own
  /// error message.
  dynamic _decodeErrorBody(dynamic data) {
    if (data is! List<int>) return data;
    try {
      final decoded = utf8.decode(data);
      try {
        return jsonDecode(decoded);
      } on FormatException {
        return decoded;
      }
    } catch (_) {
      return data;
    }
  }

  DioException _mapError(DioException error) {
    final status = error.response?.statusCode;
    final data = _decodeErrorBody(error.response?.data);

    dev.log(
      'HTTP $status ${error.requestOptions.method} ${error.requestOptions.path}\n'
      'body: $data\ntype: ${error.type}',
      name: 'DIO_ERROR',
    );

    String message = LocaleService.isArabic
        ? localizedText(
            ar: 'حدث خطأ غير متوقع',
            en: 'An unexpected error occurred',
          )
        : 'An unexpected error occurred';
    if (data is Map) {
      // Try standard single-message keys first
      final single = data['detail'] ?? data['message'] ?? data['error'];
      if (single != null) {
        message = single.toString();
      } else {
        // DRF field-level errors: {field: ["msg", ...], ...}
        final parts = <String>[];
        for (final value in data.values) {
          if (value is List) {
            parts.addAll(value.map((e) => e.toString()));
          } else if (value != null) {
            parts.add(value.toString());
          }
        }
        if (parts.isNotEmpty) message = parts.join('\n');
      }
    } else if (data is List && data.isNotEmpty) {
      // DRF's ValidationError coerces a plain string detail into a
      // single-element list before serializing (e.g. `raise
      // ValidationError("msg")` → body `["msg"]`), not a Map — this is the
      // most common raise shape across the backend, so without this branch
      // every one of those real, specific messages silently fell through to
      // the generic fallback below.
      final parts = data.map((e) => e.toString()).where((e) => e.isNotEmpty);
      if (parts.isNotEmpty) message = parts.join('\n');
    } else if (data is String && data.isNotEmpty && !_looksLikeHtml(data)) {
      // A plain-text body is usually a real backend message; an HTML body
      // (Django/nginx error page on a 500/502/504) is never something a
      // user should see raw, so it falls through to the generic message.
      message = data;
    }

    message = LocaleService.isArabic
        ? translateBackendMessage(message)
        : translateBackendMessageToEnglish(message);

    ApiException apiException;

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.unknown) {
      apiException = const NetworkException();
    } else {
      switch (status) {
        case 400:
          apiException = ValidationException(
            message,
            errors: data is Map ? Map<String, dynamic>.from(data) : {},
          );
        case 401:
          apiException = UnauthorizedException(message);
        case 403:
          apiException = ForbiddenException(message);
        case 404:
          apiException = NotFoundException(message);
        default:
          apiException = ServerException(message);
      }
    }

    return DioException(
      requestOptions: error.requestOptions,
      response: error.response,
      type: error.type,
      error: apiException,
      message: apiException.message,
    );
  }

  // ── Convenience wrappers ────────────────────────────────────────────────────
  //
  // The error interceptor maps every failure to an ApiException carried in
  // DioException.error, but Dio itself only ever throws DioException. These
  // wrappers unwrap that ApiException so callers can `on ApiException catch`.

  Future<T> _unwrap<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final apiException = e.error;
      if (apiException is ApiException) throw apiException;
      rethrow;
    }
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _unwrap(
    () => _dio.get(path, queryParameters: queryParameters, options: options),
  );

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _unwrap(
    () => _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    ),
  );

  Future<Response> patch(String path, {dynamic data, Options? options}) =>
      _unwrap(() => _dio.patch(path, data: data, options: options));

  Future<Response> put(String path, {dynamic data, Options? options}) =>
      _unwrap(() => _dio.put(path, data: data, options: options));

  Future<Response> delete(String path, {Options? options}) =>
      _unwrap(() => _dio.delete(path, options: options));

  // Decodes a JWT payload without verifying signature (client-side only)
  static Map<String, dynamic> decodeJwtPayload(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return {};
    final payload = base64Url.normalize(parts[1]);
    final decoded = utf8.decode(base64Url.decode(payload));
    return Map<String, dynamic>.from(jsonDecode(decoded));
  }
}
