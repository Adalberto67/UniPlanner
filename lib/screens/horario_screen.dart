import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/materias_provider.dart';
// Nota: No es necesario importar materia_model.dart explícitamente si se accede a través del provider,
// pero si se usan tipos específicos, se recomienda importar para mayor claridad.

/// Pantalla que muestra el horario semanal de clases.
/// Organiza las materias en pestañas por día de la semana (Lun-Sáb).
class HorarioScreen extends StatelessWidget {
  const HorarioScreen({super.key});

  // Días de la semana que se mostrarán como pestañas.
  final List<String> dias = const ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];

  @override
  Widget build(BuildContext context) {
    // Accedemos a la lista de materias desde el gestor de estado.
    final materias = Provider.of<MateriasProvider>(context).materias;

    return DefaultTabController(
      length: dias.length, // Número de pestañas igual a los días definidos.
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Mi Horario"),
          // Barra de pestañas inferior en el AppBar.
          bottom: TabBar(
            isScrollable: true, // Permite scroll si los días no caben en pantalla.
            tabs: dias.map((d) => Tab(text: d)).toList(),
          ),
        ),
        body: TabBarView(
          // Generamos una vista por cada día de la semana.
          children: dias.map((dia) {
            
            // 1. Filtrado y Aplanado de Datos:
            //    Recorremos todas las materias y extraemos cada horario individual
            //    que coincida con el día actual.
            //    Creamos una lista temporal de mapas para facilitar el ordenamiento.
            var clasesDelDia = [];
            
            for (var m in materias) {
              for (var h in m.horarios) {
                if (h.dia == dia) {
                  // Guardamos la referencia a la materia (para nombre, color) 
                  // y al horario específico (para hora inicio/fin).
                  clasesDelDia.add({'materia': m, 'horario': h});
                }
              }
            }

            // 2. Ordenamiento:
            //    Ordenamos la lista por hora de inicio (ascendente) para que
            //    las clases aparezcan en orden cronológico.
            clasesDelDia.sort((a, b) => a['horario'].inicioMinutos.compareTo(b['horario'].inicioMinutos));

            // 3. Renderizado:
            //    Si no hay clases, mostramos un mensaje de "Día Libre".
            return clasesDelDia.isEmpty 
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center, 
                    children: const [
                      Icon(Icons.free_breakfast, size: 50, color: Colors.grey), 
                      SizedBox(height: 10), 
                      Text("Día Libre")
                    ]
                  )
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: clasesDelDia.length,
                  itemBuilder: (ctx, i) {
                    final item = clasesDelDia[i];
                    final m = item['materia'];
                    final h = item['horario'];
                    
                    // Tarjeta visual para cada clase en el horario.
                    return Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: m.color, // Usamos el color asignado a la materia.
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1), 
                            blurRadius: 5, 
                            offset: const Offset(0, 3)
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          // Columna de Hora (Izquierda)
                          Column(
                            children: [
                              Text(
                                h.formatHora(h.inicioMinutos), 
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                              ),
                              const Text("|", style: TextStyle(color: Colors.white54)),
                              Text(
                                h.formatHora(h.finMinutos), 
                                style: const TextStyle(color: Colors.white70)
                              ),
                            ],
                          ),
                          const SizedBox(width: 20),
                          
                          // Columna de Información (Derecha)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.nombre, 
                                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                                ),
                                Text(
                                  "${m.aula} • ${m.profesor}", 
                                  style: const TextStyle(color: Colors.white70)
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  },
                );
          }).toList(),
        ),
      ),
    );
  }
}