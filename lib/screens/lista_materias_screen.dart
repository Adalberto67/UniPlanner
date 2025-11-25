import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/materias_provider.dart';
import 'detalle_materia_screen.dart'; 

/// Pantalla que muestra el listado general de todas las materias registradas.
/// Permite seleccionar una materia para ver su detalle y calcular calificaciones.
class ListaMateriasScreen extends StatelessWidget {
  const ListaMateriasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Consumimos la lista de materias desde el gestor de estado global.
    final materias = Provider.of<MateriasProvider>(context).materias;

    return Scaffold(
      appBar: AppBar(title: const Text("Mis Calificaciones")),
      body: materias.isEmpty 
        // Estado vacío: Mensaje amigable si no hay datos.
        ? const Center(child: Text("No hay materias registradas"))
        // Lista dinámica de tarjetas de materias.
        : ListView.builder(
            itemCount: materias.length,
            padding: const EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final materia = materias[index];
              
              // Tarjeta visual para cada elemento de la lista.
              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  // Círculo con la inicial y color de la materia.
                  leading: CircleAvatar(
                    backgroundColor: materia.color, 
                    child: Text(
                      materia.nombre.isNotEmpty ? materia.nombre[0] : "?", 
                      style: const TextStyle(color: Colors.white)
                    )
                  ),
                  title: Text(materia.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Prof: ${materia.profesor}"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  
                  // Navegación a la pantalla de detalle/calculadora.
                  onTap: () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(
                        builder: (context) => DetalleMateriaScreen(materiaId: materia.id)
                      )
                    );
                  },
                ),
              );
            },
          ),
    );
  }
}