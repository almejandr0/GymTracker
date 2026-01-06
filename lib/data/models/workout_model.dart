import 'package:isar/isar.dart';

part 'workout_model.g.dart';

@collection
class WorkoutModel {
  Id id = Isar.autoIncrement;

  late String title;

  late DateTime date;

  List<ExerciseLog> exercises = [];
}

@embedded
class ExerciseLog{
  late String name;
  double weight = 0.0;
  int reps = 0;
  int sets = 0;
  String? notes;
}