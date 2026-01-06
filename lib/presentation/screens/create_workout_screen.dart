import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/workout_model.dart';
import '../../data/datasources/isar_datasource.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../providers/workout_provider.dart';

class CreateWorkoutScreen extends ConsumerStatefulWidget {
  const CreateWorkoutScreen({super.key});

  @override
  ConsumerState<CreateWorkoutScreen> createState() => _CreateWorkoutScreenState();
}

class _CreateWorkoutScreenState extends ConsumerState<CreateWorkoutScreen> {
  // Controlador para el título del entreno
  final _titleController = TextEditingController();
  
  // lista temporal de ejercicios que vamos agregando
  final List<ExerciseLog> _exercises = [];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  // funcion para agregar un ejercicio a la lista
  void _addExercise() {
    setState(() {
      _exercises.add(ExerciseLog()
        ..name = ""
        ..weight = 0
        ..reps = 0
        ..sets = 0);
    });
  }

  // Función para guardar todo en la BD
  Future<void> _saveWorkout() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ponle nombre al entreno, máquina 🦾')),
      );
      return;
    }

    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un ejercicio')),
      );
      return;
    }

    // 1. Crear el objeto Workout completo
    final newWorkout = WorkoutModel()
      ..title = _titleController.text
      ..date = DateTime.now()
      ..exercises = _exercises; // Guardamos la lista que creamos

    // 2. Obtener la instancia de Isar y guardar
    final isar = await ref.read(isarProvider.future);
    await WorkoutRepositoryImpl(isar).saveWorkout(newWorkout);

    // 3. Avisar a la lista de Home que se actualice
    ref.invalidate(workoutsListProvider);

    // 4. Volver atrás
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Entrenamiento')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveWorkout,
        icon: const Icon(Icons.save),
        label: const Text("Guardar"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Nombre del Entreno',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.fitness_center),
              ),
            ),
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ejercicios', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.tealAccent),
                  onPressed: _addExercise, 
                )
              ],
            ),
            
            Expanded(
              child: _exercises.isEmpty
                  ? const Center(child: Text('Toca el + para agregar ejercicios'))
                  : ListView.builder(
                      itemCount: _exercises.length,
                      itemBuilder: (context, index) {
                        final exercise = _exercises[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                
                                TextField(
                                  decoration: InputDecoration(
                                    labelText: 'Ejercicio #${index + 1}',
                                    icon: const Icon(Icons.run_circle_outlined),
                                  ),
                                  onChanged: (val) => exercise.name = val,
                                ),
                                Row(
                                  children: [
                
                                    Expanded(
                                      child: TextField(
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(labelText: 'Kilos'),
                                        onChanged: (val) => exercise.weight = double.tryParse(val) ?? 0,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                               
                                    Expanded(
                                      child: TextField(
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(labelText: 'Series'),
                                        onChanged: (val) => exercise.sets = int.tryParse(val) ?? 0,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                            
                                    Expanded(
                                      child: TextField(
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(labelText: 'Reps'),
                                        onChanged: (val) => exercise.reps = int.tryParse(val) ?? 0,
                                      ),
                                    ),

                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () {
                                        setState(() {
                                          _exercises.removeAt(index);
                                        });
                                      },
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}