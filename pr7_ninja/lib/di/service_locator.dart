import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../features/exercises/data/exercises_api_service.dart';
import '../network/dio_client.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  if (getIt.isRegistered<Dio>()) {
    return;
  }

  getIt.registerLazySingleton<Dio>(createDioClient);
  getIt.registerLazySingleton<ExercisesApiService>(
    () => ExercisesApiService(getIt<Dio>()),
  );
}
