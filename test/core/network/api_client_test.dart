import 'dart:convert';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studenthub_app/core/network/api_client.dart';

/// Answers every request with the next queued response and remembers what was sent.
class FakeServer implements HttpClientAdapter {
  final responses = <(Map<String, dynamic>, Map<String, List<String>>)>[];
  final requests = <RequestOptions>[];

  void reply(Map<String, dynamic> body, {Map<String, List<String>> headers = const {}}) =>
      responses.add((body, headers));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (body, headers) = responses.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        ...headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeServer server;
  late ApiClient api;

  setUp(() {
    server = FakeServer();
    api = ApiClient(
      dio: Dio(BaseOptions(baseUrl: 'https://hub.test'))..httpClientAdapter = server,
      cookies: CookieJar(),
    );
  });

  test('returns the data of a GraphQL answer', () async {
    server.reply({
      'data': {
        'session': {'id': 'abc'},
      },
    });

    final data = await api.graphql('query session { session { id } }');

    expect(data['session'], {'id': 'abc'});
    expect(server.requests.single.path, '/graphql');
  });

  test('turns a GraphQL error into an exception with its type', () async {
    server.reply({
      'errors': [
        {
          'message': 'Authentication required',
          'extensions': {'type': 'Exceptions::NotAuthorized'},
        },
      ],
    });

    final call = api.graphql('query currentUser { currentUser { id } }');

    await expectLater(
      call,
      throwsA(isA<GraphqlException>().having((error) => error.isNotAuthorized, 'isNotAuthorized', isTrue)),
    );
  });

  test('sends back the CSRF token the server last gave', () async {
    server
      ..reply(
        {'data': {}},
        headers: {
          'CSRF-Token': ['token-1'],
        },
      )
      ..reply({'data': {}});

    await api.graphql('query a { a }');
    await api.graphql('query b { b }');

    expect(server.requests.first.headers['X-CSRF-Token'], isNull);
    expect(server.requests.last.headers['X-CSRF-Token'], 'token-1');
  });
}
