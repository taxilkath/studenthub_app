import 'dart:convert';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studenthub_app/core/auth/microsoft_sign_in.dart';
import 'package:studenthub_app/core/network/api_client.dart';

class FakeServer implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final bodies = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    bodies.add(requestStream == null ? '' : utf8.decode(await requestStream.expand((chunk) => chunk).toList()));

    if (options.path == '/api/v1/signshow') {
      return ResponseBody.fromString(
        '{}',
        200,
        headers: {
          'CSRF-Token': ['csrf-1'],
          'set-cookie': ['_zammad_session_x=anonymous; path=/'],
        },
      );
    }
    if (options.path == '/auth/microsoft_office365') {
      return ResponseBody.fromString(
        '',
        302,
        headers: {
          'location': ['https://login.microsoftonline.com/tenant/oauth2/v2.0/authorize?state=s1'],
        },
      );
    }
    return ResponseBody.fromString(
      '',
      302,
      headers: {
        'location': ['/mobile'],
        'set-cookie': ['_zammad_session_x=signed-in; path=/'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeServer server;
  late CookieJar cookies;
  late MicrosoftSignIn signIn;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeServer();
    cookies = CookieJar();
    final api = ApiClient(
      dio: Dio(BaseOptions(baseUrl: 'https://hub.test'))..httpClientAdapter = server,
      cookies: cookies,
    );
    signIn = MicrosoftSignIn(api);
  });

  test('start posts the CSRF token and returns Microsoft\'s page', () async {
    final page = await signIn.start();

    expect(page.host, 'login.microsoftonline.com');
    expect(server.bodies.last, contains('authenticity_token=csrf-1'));
    expect(server.requests.last.queryParameters['fingerprint'], hasLength(32));
  });

  test('the fingerprint stays the same for the install', () async {
    await signIn.start();
    await signIn.start();

    final fingerprints = server.requests
        .where((request) => request.path == '/auth/microsoft_office365')
        .map((request) => request.queryParameters['fingerprint']);
    expect(fingerprints.toSet(), hasLength(1));
  });

  test('only the server\'s callback is caught', () {
    expect(signIn.isCallback(Uri.parse('https://hub.test/auth/microsoft_office365/callback?code=c')), isTrue);
    expect(
      signIn.isCallback(Uri.parse('https://login.microsoftonline.com/auth/microsoft_office365/callback')),
      isFalse,
    );
    expect(signIn.isCallback(Uri.parse('https://hub.test/mobile')), isFalse);
  });

  test('complete keeps the signed-in session cookie', () async {
    await signIn.complete(Uri.parse('https://hub.test/auth/microsoft_office365/callback?code=c&state=s1'));

    final saved = await cookies.loadForRequest(Uri.parse('https://hub.test/graphql'));
    expect(saved.single.value, 'signed-in');
  });
}
