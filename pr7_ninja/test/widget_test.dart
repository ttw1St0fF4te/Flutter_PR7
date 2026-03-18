// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:pr7_ninja/di/service_locator.dart';
import 'package:pr7_ninja/features/exercises/data/exercise_model.dart';
import 'package:pr7_ninja/features/exercises/data/exercises_api_service.dart';

import 'package:pr7_ninja/main.dart';

void main() {
  testWidgets('Exercises page smoke test', (WidgetTester tester) async {
    await getIt.reset();
    getIt.registerLazySingleton<ExercisesApiService>(
      _FakeExercisesApiService.new,
    );

    await tester.pumpWidget(const MyApp());

    expect(find.text('Ninja Exercises'), findsOneWidget);
    expect(find.text('Найти упражнения'), findsOneWidget);
  });
}

class _FakeExercisesApiService extends ExercisesApiService {
  _FakeExercisesApiService() : super(Dio());

  @override
  Future<List<Exercise>> fetchExercises({
    required String name,
    required String muscle,
    required String difficulty,
  }) async {
    return const <Exercise>[];
  }
}
