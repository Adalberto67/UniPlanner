import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/materia_model.dart';
import '../providers/materias_provider.dart';

/// Pantalla principal para ver el detalle de una materia, sus parciales y calcular promedios.
/// Muestra pestañas dinámicas dependiendo del estado de la materia (ej. si tiene examen final).
class DetalleMateriaScreen extends StatelessWidget {
  final String materiaId;

  const DetalleMateriaScreen({super.key, required this.materiaId});

  @override
  Widget build(BuildContext context) {
    // Escuchamos cambios en el provider para actualizar la UI en tiempo real (ej. al guardar notas).
    final provider = context.watch<MateriasProvider>();
    
    Materia materia;
    try {
      materia = provider.materias.firstWhere((m) => m.id == materiaId);
    } catch (e) {
      // Manejo de error si la materia fue eliminada mientras se veía.
      return const Scaffold(body: Center(child: Text("Materia no encontrada")));
    }

    final estado = materia.obtenerEstadoActual();
    
    // Lógica para mostrar la pestaña "Final":
    // Se muestra SIEMPRE, EXCEPTO si es Artículo 57 (ya que estas materias no tienen derecho a final/extra).
    // También verificamos si el estado actual amerita mostrar la pestaña (ordinarios, extras o recursamientos con historial).
    bool mostrarFinal = !materia.esArticulo57 && 
                        (estado == EstadoMateria.ordinarioPendiente || 
                         estado == EstadoMateria.ordinarioAprobado || 
                         estado == EstadoMateria.ordinarioReprobado ||
                         estado == EstadoMateria.extraordinarioPendiente ||
                         estado == EstadoMateria.extraordinarioAprobado ||
                         (estado == EstadoMateria.recursamiento && materia.notaExamenFinal != null));

    // Determinamos los colores de la interfaz según el estado académico (Semáforo visual).
    Color colorFondo;
    Color colorTexto;
    
    switch (estado) {
      case EstadoMateria.pendiente:
        colorFondo = Colors.grey.shade200;
        colorTexto = Colors.grey.shade800;
        break;
      case EstadoMateria.exento:
      case EstadoMateria.ordinarioAprobado:
      case EstadoMateria.extraordinarioAprobado:
        colorFondo = Colors.green.shade100;
        colorTexto = Colors.green.shade800;
        break;
      case EstadoMateria.cursando:
        colorFondo = Colors.blue.shade50;
        colorTexto = Colors.blue.shade800;
        break;
      case EstadoMateria.ordinarioPendiente:
        colorFondo = Colors.orange.shade100;
        colorTexto = Colors.orange.shade900;
        break;
      default: // Reprobados, Extra Pendiente o Recursamiento
        colorFondo = Colors.red.shade100;
        colorTexto = Colors.red.shade800;
    }

    return DefaultTabController(
      length: mostrarFinal ? 3 : 2, // Ajustamos la cantidad de pestañas dinámicamente.
      child: Scaffold(
        appBar: AppBar(
          title: Text(materia.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: materia.color,
          foregroundColor: Colors.white,
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorWeight: 3,
            tabs: [
              const Tab(text: "Parcial 1"),
              const Tab(text: "Parcial 2"),
              if (mostrarFinal) const Tab(text: "Final"),
            ],
          ),
        ),
        body: Column(
          children: [
            // --- BANNER DE ESTADO ---
            // Muestra el mensaje principal (ej. "¡Felicidades! Exentas") y el promedio actual.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
              decoration: BoxDecoration(
                color: colorFondo,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 3))]
              ),
              child: Column(
                children: [
                  Text(
                    materia.obtenerMensajeEstado(),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 5),
                  if (estado != EstadoMateria.pendiente)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20)
                      ),
                      child: Text(
                        materia.obtenerTextoPromedio(), 
                        style: TextStyle(color: colorTexto.withOpacity(0.9), fontWeight: FontWeight.w600)
                      ),
                    ),
                ],
              ),
            ),
            
            // --- CONTENIDO DE PESTAÑAS ---
            Expanded(
              child: TabBarView(
                children: [
                  _ParcialView(materia: materia, numParcial: 1),
                  _ParcialView(materia: materia, numParcial: 2),
                  if (mostrarFinal) _FinalView(materia: materia),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vista individual para cada parcial. Muestra la nota total y el desglose de rubros.
class _ParcialView extends StatelessWidget {
  final Materia materia;
  final int numParcial;

  const _ParcialView({required this.materia, required this.numParcial});

  @override
  Widget build(BuildContext context) {
    final parcial = numParcial == 1 ? materia.parcial1 : materia.parcial2;
    final total = parcial.obtenerCalificacionTotal();
    final bool estaConfigurado = parcial.rubros.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Tarjeta principal con la calificación del parcial
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                Text("Nota Parcial $numParcial", style: const TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500)),
                const SizedBox(height: 10),
                Text(
                  estaConfigurado ? total.toStringAsFixed(2) : "--",
                  style: TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: materia.color),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text("Ponderados"),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: materia.color)
                        ),
                        onPressed: () => _mostrarConfiguracion(context),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.edit),
                        label: const Text("Calificar"),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          backgroundColor: materia.color,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                        ),
                        onPressed: () => _mostrarCapturaNotas(context),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: 25),
        
        // Lista de rubros detallada
        const Text("Desglose de Calificación:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
        const SizedBox(height: 10),
        
        if (!estaConfigurado) 
           const Padding(padding: EdgeInsets.all(20), child: Center(child: Text("No has configurado los ponderados aún.", style: TextStyle(color: Colors.grey)))),
        
        ...parcial.rubros.map((r) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        // Normalizamos la barra de progreso a 0-1 independientemente de la escala usada
                        value: r.nota / (r.nota > 10 ? 100 : 10), 
                        minHeight: 6,
                        backgroundColor: Colors.grey[100], 
                        color: materia.color.withOpacity(0.8)
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(r.nota.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text("${r.porcentaje}%", style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              )
            ],
          ),
        )).toList(),
      ],
    );
  }

  // Métodos auxiliares para abrir los modales
  void _mostrarConfiguracion(BuildContext context) {
    showModalBottomSheet(
      context: context, 
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => ConfigurarPonderadosModal(materia: materia, numParcial: numParcial)
    );
  }

  void _mostrarCapturaNotas(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => CapturarNotasModal(materia: materia, numParcial: numParcial)
    );
  }
}

/// Vista para capturar la calificación del examen final o extraordinario.
class _FinalView extends StatefulWidget {
  final Materia materia;
  const _FinalView({required this.materia});

  @override
  State<_FinalView> createState() => _FinalViewState();
}

class _FinalViewState extends State<_FinalView> {
  late TextEditingController ctrl;

  @override
  void initState() {
    super.initState();
    ctrl = TextEditingController(text: widget.materia.notaExamenFinal?.toString() ?? "");
  }

  // Actualiza el campo de texto si la nota cambia externamente (reactividad).
  @override
  void didUpdateWidget(covariant _FinalView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.materia.notaExamenFinal != widget.materia.notaExamenFinal) {
      String nuevaNota = widget.materia.notaExamenFinal?.toString() ?? "";
      if (ctrl.text != nuevaNota) {
        ctrl.text = nuevaNota;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String titulo = "EXAMEN FINAL";
    String subtitulo = "Introduce tu calificación:";
    
    // Cambiamos el título dinámicamente si es extraordinario
    final estado = widget.materia.obtenerEstadoActual();
    if (estado == EstadoMateria.extraordinarioPendiente || estado == EstadoMateria.extraordinarioAprobado) {
      titulo = "EXAMEN EXTRAORDINARIO";
      subtitulo = "Calificación única del examen:";
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 10),
        Text(subtitulo, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 30),
        
        // Campo de entrada grande para la nota final
        Center(
          child: Container(
            width: 200,
            decoration: BoxDecoration(
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))]
            ),
            child: TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.black87),
              decoration: InputDecoration(
                hintText: "-",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 20)
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: () {
              FocusScope.of(context).unfocus(); // Cierra el teclado
              double? val = double.tryParse(ctrl.text);
              Provider.of<MateriasProvider>(context, listen: false).actualizarFinal(widget.materia.id, val);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF), 
              foregroundColor: Colors.white, 
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))
            ),
            child: const Text("GUARDAR CALIFICACIÓN FINAL", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ),
        
        const SizedBox(height: 30),
        
        // Botones de navegación para mejorar el flujo de usuario (UX)
        SizedBox(
          width: double.infinity,
          height: 55,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            label: const Text("Elegir otra materia"),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF6C63FF),
              side: const BorderSide(color: Color(0xFF6C63FF), width: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))
            ),
          ),
        ),

        const SizedBox(height: 15),

        SizedBox(
          width: double.infinity,
          height: 55,
          child: TextButton.icon(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            icon: Icon(Icons.home_rounded, color: Colors.grey[600]),
            label: Text("Regresar al Menú Principal", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          ),
        )
      ],
    );
  }
}

/// Modal para configurar los porcentajes de evaluación (Ej. Tareas 60%, Examen 40%).
class ConfigurarPonderadosModal extends StatefulWidget {
  final Materia materia;
  final int numParcial;
  const ConfigurarPonderadosModal({super.key, required this.materia, required this.numParcial});
  @override
  _ConfigurarPonderadosModalState createState() => _ConfigurarPonderadosModalState();
}

class _ConfigurarPonderadosModalState extends State<ConfigurarPonderadosModal> {
  List<Rubro> rubrosTemporales = [];
  
  @override
  void initState() {
    super.initState();
    var parcial = widget.numParcial == 1 ? widget.materia.parcial1 : widget.materia.parcial2;
    // Copia profunda de la lista para editar sin afectar el modelo original hasta guardar.
    rubrosTemporales = parcial.rubros.map((r) => Rubro(nombre: r.nombre, porcentaje: r.porcentaje, nota: r.nota)).toList();
    
    // Valores por defecto si está vacío
    if (rubrosTemporales.isEmpty) {
      rubrosTemporales.add(Rubro(nombre: "Tareas", porcentaje: 60));
      rubrosTemporales.add(Rubro(nombre: "Examen", porcentaje: 40));
    }
  }

  void _guardar() {
    double total = rubrosTemporales.fold(0, (sum, item) => sum + item.porcentaje);
    // Validación estricta: La suma debe ser 100%
    if (total < 99.9 || total > 100.1) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("La suma debe ser 100% (Actual: ${total.toStringAsFixed(1)}%)"), backgroundColor: Colors.red));
      return;
    }
    Provider.of<MateriasProvider>(context, listen: false).actualizarParcial(widget.materia.id, widget.numParcial, rubrosTemporales);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Configurar Ponderados", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SizedBox(
            height: 250,
            child: ListView.builder(
              itemCount: rubrosTemporales.length,
              itemBuilder: (ctx, i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(flex: 2, child: TextFormField(initialValue: rubrosTemporales[i].nombre, decoration: const InputDecoration(labelText: "Concepto", border: OutlineInputBorder()), onChanged: (v) => rubrosTemporales[i].nombre = v)),
                      const SizedBox(width: 10),
                      Expanded(flex: 1, child: TextFormField(initialValue: rubrosTemporales[i].porcentaje.toString(), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "%", border: OutlineInputBorder()), onChanged: (v) => rubrosTemporales[i].porcentaje = double.tryParse(v) ?? 0)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => rubrosTemporales.removeAt(i))),
                    ],
                  ),
                );
              },
            ),
          ),
          OutlinedButton.icon(onPressed: () => setState(() => rubrosTemporales.add(Rubro(nombre: "", porcentaje: 0))), icon: const Icon(Icons.add), label: const Text("Agregar Rubro")),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _guardar, style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(15)), child: const Text("GUARDAR CAMBIOS"))),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

/// Modal para ingresar las calificaciones numéricas de cada rubro.
class CapturarNotasModal extends StatefulWidget {
  final Materia materia;
  final int numParcial;
  const CapturarNotasModal({super.key, required this.materia, required this.numParcial});
  @override
  _CapturarNotasModalState createState() => _CapturarNotasModalState();
}

class _CapturarNotasModalState extends State<CapturarNotasModal> {
  List<Rubro> rubrosTemporales = [];
  
  @override
  void initState() {
    super.initState();
    var parcial = widget.numParcial == 1 ? widget.materia.parcial1 : widget.materia.parcial2;
    rubrosTemporales = parcial.rubros.map((r) => Rubro(nombre: r.nombre, porcentaje: r.porcentaje, nota: r.nota)).toList();
  }
  
  void _guardar() {
    Provider.of<MateriasProvider>(context, listen: false).actualizarParcial(widget.materia.id, widget.numParcial, rubrosTemporales);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Calificar Parcial ${widget.numParcial}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          if(rubrosTemporales.isEmpty) 
            const Padding(padding: EdgeInsets.all(20), child: Text("Primero configura los ponderados", style: TextStyle(color: Colors.red))),
          
          ...rubrosTemporales.map((rubro) => Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text("${rubro.nombre} (${rubro.porcentaje}%)", style: const TextStyle(fontSize: 16))),
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    initialValue: rubro.nota.toString(),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(vertical: 10)),
                    onChanged: (v) => rubro.nota = double.tryParse(v) ?? 0,
                  ),
                )
              ],
            ),
          )).toList(),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _guardar, style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(15)), child: const Text("GUARDAR NOTAS"))),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}