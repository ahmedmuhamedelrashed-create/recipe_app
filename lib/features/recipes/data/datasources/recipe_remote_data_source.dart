import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../models/recipe_model.dart';

class RecipeRemoteDataSource {
  RecipeRemoteDataSource(this._dio);

  final Dio _dio;

  /// `limit=0` returns every recipe (50 at the time of writing) in one call,
  /// which is why the app caches and filters the whole catalog locally.
  Future<List<RecipeModel>> fetchAll() => _guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/recipes',
          queryParameters: {'limit': 0},
        );
        final list = response.data?['recipes'];
        if (list is! List) throw const UnexpectedFailure();
        return list
            .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<RecipeModel> fetchById(int id) => _guard(() async {
        final response = await _dio.get<Map<String, dynamic>>('/recipes/$id');
        final data = response.data;
        if (data == null) throw const UnexpectedFailure();
        return RecipeModel.fromJson(data);
      });

  /// The single place where Dio errors become [Failure]s.
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.connectionError =>
          const NetworkFailure(),
        DioExceptionType.badResponse => switch (e.response?.statusCode) {
            404 => const NotFoundFailure(),
            429 => const RateLimitedFailure(),
            final code => ServerFailure(code),
          },
        _ => const NetworkFailure(),
      };
    } on TypeError {
      throw const UnexpectedFailure();
    }
  }
}
