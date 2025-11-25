import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/materias_provider.dart';
import '../models/materia_model.dart';
import 'agregar_materia_screen.dart';

/// Pantalla para listar, editar y eliminar las materias registradas.
/// Permite gestionar el inventario de asignaturas del usuario.
class GestionarMateriasScreen extends StatelessWidget {
  const GestionarMateriasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Acceso al provider para leer la lista de materias en tiempo real.
    final materias = Provider.of<MateriasProvider>(context).materias;

    return Scaffold(
      appBar: AppBar(title: const Text("Mis Materias")),
      body: materias.isEmpty
          // Mensaje amigable si no hay datos.
          ? const Center(child: Text("No tienes materias registradas"))
          // Lista optimizada para renderizar elementos dinámicos.
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: materias.length,
              itemBuilder: (context, index) {
                final materia = materias[index];
                
                // Tarjeta individual para cada materia.
                return Card(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: ListTile(
                    // Indicador visual del color de la materia.
                    leading: CircleAvatar(
                      backgroundColor: materia.color, 
                      child: Text(materia.nombre[0], style: const TextStyle(color: Colors.white))
                    ),
                    title: Text(materia.nombre),
                    subtitle: Text(materia.aula),
                    // Botones de acción: Editar y Eliminar.
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            // Navegación a la pantalla de edición pasando la materia seleccionada.
                            Navigator.push(context, MaterialPageRoute(builder: (context) => AgregarMateriaScreen(materiaParaEditar: materia)));
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            _confirmarEliminar(context, materia);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  /// Muestra un diálogo de alerta para confirmar la eliminación de una materia.
  /// Evita borrados accidentales de datos importantes.
  void _confirmarEliminar(BuildContext context, Materia materia) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("¿Eliminar materia?"),
        content: Text("Se borrarán todas las calificaciones de ${materia.nombre}."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), 
            child: const Text("Cancelar")
          ),
          TextButton(
            onPressed: () {
              // Llamada al provider para eliminar la materia de la persistencia.
              Provider.of<MateriasProvider>(context, listen: false).eliminarMateria(materia.id);
              Navigator.pop(ctx);
            },
            child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}