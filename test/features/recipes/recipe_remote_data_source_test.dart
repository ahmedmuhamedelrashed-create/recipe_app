import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/core/error/failures.dart';
import 'package:recipe_app/features/recipes/data/datasources/recipe_remote_data_source.dart';

import '../../support/fixtures.dart';

/// Answers every request with [handler]'s result. No network involved.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions) handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async {
    lastRequest = options;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, int status) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {Headers.contentTypeHeader: ['application/json']},
    );

RecipeRemoteDataSource _source(_FakeAdapter adapter) =>
    RecipeRemoteDataSource(Dio(BaseOptions(baseUrl: 'https://example.test'))..httpClientAdapter = adapter);

void main() {
  test('fetchAll requests limit=0 and parses the list', () async {
    final adapter = _FakeAdapter((_) => _json({'recipes': [recipeJson(id: 1), recipeJson(id: 2)], 'total': 2}, 200));
    final result = await _source(adapter).fetchAll();
    expect(result.map((r) => r.id), [1, 2]);
    expect(adapter.lastRequest!.uri.path, '/recipes');
    expect(adapter.lastRequest!.queryParameters['limit'], 0);
  });

  test('fetchById hits /recipes/:id', () async {
    final adapter = _FakeAdapter((_) => _json(recipeJson(id: 7), 200));
    expect((await _source(adapter).fetchById(7)).id, 7);
    expect(adapter.lastRequest!.uri.path, '/recipes/7');
  });

  test('404 -> NotFoundFailure', () {
    final source = _source(_FakeAdapter((_) => _json({'message': 'nope'}, 404)));
    expect(source.fetchById(999), throwsA(isA<NotFoundFailure>()));
  });

  test('429 -> RateLimitedFailure', () {
    final source = _source(_FakeAdapter((_) => _json({}, 429)));
    expect(source.fetchAll(), throwsA(isA<RateLimitedFailure>()));
  });

  test('500 -> ServerFailure with the status code', () {
    final source = _source(_FakeAdapter((_) => _json({}, 503)));
    expect(source.fetchAll(), throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 503)));
  });

  test('connection error -> NetworkFailure', () {
    final source = _source(_FakeAdapter((o) => throw DioException.connectionError(requestOptions: o, reason: 'offline')));
    expect(source.fetchAll(), throwsA(isA<NetworkFailure>()));
  });

  test('unexpected body shape -> UnexpectedFailure', () {
    final source = _source(_FakeAdapter((_) => _json({'recipes': 'not a list'}, 200)));
    expect(source.fetchAll(), throwsA(isA<UnexpectedFailure>()));
  });
}
