import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/workout_model.dart'; // Importamos el modelo que creaste

//este provider es el unico encargado de abrir la base de datos
final isarProvider = FutureProvider<Isar>((ref) async {
  // obtenemos la ruta donde la app tiene permiso para guardar archivos
  final dir = await getApplicationDocumentsDirectory();

  //revisamos si isar ya esta abierto para no abrirlo dos veces
  if (Isar.instanceNames.isEmpty) {
    //abrimos la base de datos registrando nuestros esquemas
    return await Isar.open(
      [WorkoutModelSchema], //aqui se usa el codigo generado
      directory: dir.path,
      inspector: true, //para ver la DB en tiempo real (util para debug)
    );
  }

  //si ya esta abierta devolvemos la instancia existente
  return Isar.getInstance()!;
});