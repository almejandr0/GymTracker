import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_tracker_app/presentation/screens/create_workout_screen.dart';
import 'package:gym_tracker_app/presentation/screens/workout_detail_screen.dart';
import 'package:intl/intl.dart'; // Para formatear la fecha
import '../../data/datasources/isar_datasource.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../providers/workout_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // hacemos un watch la lista de entrenamientos
    final workoutsAsync = ref.watch(workoutsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gym Tracker'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateWorkoutScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: workoutsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (err, stack) => Center(child: Text('Error: $err')),
        
        data: (workouts) {
          if (workouts.isEmpty) {
            return const Center(
              child: Text('No hay entrenamientos. ¡Dale al +!'),
            );
          }
          
          return ListView.builder(
            itemCount: workouts.length,
            itemBuilder: (context, index) {
              final workout = workouts[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.fitness_center),
                  ),
                  title: Text(workout.title),
                  subtitle: Text(
                    DateFormat('EEEE, d MMM yyyy').format(workout.date),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkoutDetailScreen(workout: workout),
                      ),
                    );
                  },
                                trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () async {
                      // Borrar el entreno
                      final isar = await ref.read(isarProvider.future);
                      await WorkoutRepositoryImpl(isar).deleteWorkout(workout.id);
                      // Refrescar la lista
                      ref.invalidate(workoutsListProvider);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}