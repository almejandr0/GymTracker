import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_tracker_app/data/models/workout_model.dart';
import '../../data/datasources/isar_datasource.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../../domain/repositories/workout_repository.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {

  final isarAsync = ref.watch(isarProvider);

  return isarAsync.when(
    data: (isar) => WorkoutRepositoryImpl(isar),
    loading: () => throw UnimplementedError('Esperando a la BD...'), 
    error: (e, s) => throw e,
  );
});

  final workoutsListProvider = FutureProvider<List<WorkoutModel>>((ref) async{

    final isar = await ref.watch(isarProvider.future);

    final repository = WorkoutRepositoryImpl(isar);

    return repository.getWorkouts();
  });