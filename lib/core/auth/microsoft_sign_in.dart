import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/api_client.dart';

/// Microsoft 365 sign-in through the server's OmniAuth flow, with the app's own session:
/// the app starts it (as the web login page's form does), only Microsoft's page is shown in a
/// web view, and Microsoft's answer is handed back to the server by the app, which then holds
/// the signed-in session cookie.
class MicrosoftSignIn {
  MicrosoftSignIn(this._api, [FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _callbackPath = '/auth/microsoft_office365/callback';
  static const _fingerprintKey = 'device.fingerprint';

  final ApiClient _api;
  final FlutterSecureStorage _storage;

  Uri get _server => Uri.parse(_api.dio.options.baseUrl);

  /// Returns Microsoft's sign-in page for this attempt.
  Future<Uri> start() async {
    // Any request hands out a session and its CSRF token.
    await _api.dio.get<void>('/api/v1/signshow');

    final response = await _api.dio.post<void>(
      '/auth/microsoft_office365',
      queryParameters: {'fingerprint': await _fingerprint()},
      data: {'authenticity_token': _api.csrfToken},
      options: _noRedirects.copyWith(contentType: Headers.formUrlEncodedContentType),
    );
    final location = response.headers.value('location');
    if (location == null) throw StateError('The server did not start Microsoft sign-in.');
    return _server.resolve(location);
  }

  bool isCallback(Uri url) => url.host == _server.host && url.path == _callbackPath;

  /// Hands Microsoft's answer to the server, which signs the session in.
  Future<void> complete(Uri callback) => _api.dio.getUri<void>(callback, options: _noRedirects);

  static final _noRedirects = Options(
    followRedirects: false,
    validateStatus: (status) => status != null && status < 400,
  );

  /// Zammad tells users about sign-ins from new devices by this value, so it stays the same per install.
  Future<String> _fingerprint() async {
    final saved = await _storage.read(key: _fingerprintKey);
    if (saved != null) return saved;

    final random = Random.secure();
    final fingerprint = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _fingerprintKey, value: fingerprint);
    return fingerprint;
  }
}

final microsoftSignInProvider = Provider<MicrosoftSignIn>((ref) => MicrosoftSignIn(ref.read(apiClientProvider)));
