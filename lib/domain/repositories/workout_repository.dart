import '../../data/models/workout_model.dart';

abstract class WorkoutRepository {
  //obtener los entrenamientos
  Future<List<WorkoutModel>> getWorkouts();

  //guardar un entrenamiento nuevo
  Future<void> saveWorkout(WorkoutModel workout);

  //borrar un entrenamiento
  Future<void> deleteWorkout(int id);
}