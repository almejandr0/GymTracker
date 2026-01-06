import 'package:isar/isar.dart';
import '../../domain/repositories/workout_repository.dart';
import '../models/workout_model.dart';

class WorkoutRepositoryImpl implements WorkoutRepository{
  final Isar isar;

  WorkoutRepositoryImpl(this.isar);

  @override
  Future<List<WorkoutModel>> getWorkouts() async {
    // SELECT * FROM workouts ORDER BY date DESC
    return await isar.workoutModels.where().sortByDateDesc().findAll();
  }

  @override
  Future<void> saveWorkout(WorkoutModel workout) async {
    //transaccion sincrona para guardar
    await isar.writeTxn(() async {
      await isar.workoutModels.put(workout);
    });
  }

  @override
  Future<void> deleteWorkout(int id) async {
    await isar.writeTxn(() async {
      await isar.workoutModels.delete(id);
    });
  }
}