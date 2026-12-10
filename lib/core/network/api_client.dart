import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/server_config.dart';
import 'secure_cookie_storage.dart';

/// A GraphQL error as Zammad reports it (`extensions.type`, e.g. `Exceptions::NotAuthorized`).
class GraphqlException implements Exception {
  GraphqlException(this.message, {this.type});

  final String message;
  final String? type;

  bool get isNotAuthorized => type?.contains('NotAuthorized') ?? false;

  @override
  String toString() => message;
}

/// Talks to Zammad the way the web app does: the session cookie, and the CSRF token the
/// server hands out in each response, sent back on REST writes (`/graphql` needs none).
class ApiClient {
  ApiClient({Dio? dio, CookieJar? cookies})
    : cookies = cookies ?? PersistCookieJar(storage: SecureCookieStorage()),
      dio = dio ?? Dio(BaseOptions(baseUrl: ServerConfig.url)) {
    this.dio.options
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 30)
      ..headers['Accept'] = 'application/json';
    this.dio.interceptors
      ..add(CookieManager(this.cookies))
      ..add(InterceptorsWrapper(onRequest: _addCsrfToken, onResponse: _keepCsrfToken));
  }

  final Dio dio;
  final CookieJar cookies;
  String? _csrfToken;

  /// The last CSRF token the server handed out, for forms posted outside GraphQL.
  String? get csrfToken => _csrfToken;

  void _addCsrfToken(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _csrfToken;
    if (token != null) options.headers['X-CSRF-Token'] = token;
    handler.next(options);
  }

  void _keepCsrfToken(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final token = response.headers.value('CSRF-Token');
    if (token != null) _csrfToken = token;
    handler.next(response);
  }

  /// Runs a GraphQL operation and returns its `data`, or throws the first error.
  Future<Map<String, dynamic>> graphql(String query, {Map<String, dynamic>? variables}) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/graphql',
      data: {'query': query, 'variables': ?variables},
    );
    final body = response.data ?? const {};
    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first as Map<String, dynamic>;
      final extensions = first['extensions'] as Map<String, dynamic>?;
      throw GraphqlException(first['message'] as String? ?? 'Unknown error', type: extensions?['type'] as String?);
    }
    return body['data'] as Map<String, dynamic>? ?? const {};
  }

  Future<void> clearSession() async {
    _csrfToken = null;
    await cookies.deleteAll();
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
