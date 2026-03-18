import 'package:dio/dio.dart';

import 'exercise_model.dart';

class ExercisesApiService {
  ExercisesApiService(this._dio);

  final Dio _dio;

  Future<List<Exercise>> fetchExercises({
    required String name,
    required String muscle,
    required String difficulty,
  }) async {
    final queryParameters = <String, dynamic>{
      if (name.isNotEmpty) 'name': name,
      if (muscle.isNotEmpty) 'muscle': muscle,
      if (difficulty.isNotEmpty) 'difficulty': difficulty,
    };

    final response = await _dio.get<dynamic>(
      '/exercises',
      queryParameters: queryParameters,
    );

    final data = response.data;
    if (data is! List) {
      throw const FormatException('Unexpected server response.');
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(Exercise.fromJson)
        .toList(growable: false);
  }
}
