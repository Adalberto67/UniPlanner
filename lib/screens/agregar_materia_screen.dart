import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/materia_model.dart';
import '../providers/materias_provider.dart';

/// Pantalla de formulario para Crear o Editar una materia.
/// Si se recibe [materiaParaEditar], la pantalla se prellena con sus datos.
class AgregarMateriaScreen extends StatefulWidget {
  final Materia? materiaParaEditar;

  const AgregarMateriaScreen({super.key, this.materiaParaEditar});

  @override
  _AgregarMateriaScreenState createState() => _AgregarMateriaScreenState();
}

class _AgregarMateriaScreenState extends State<AgregarMateriaScreen> {
  // Clave global para validar el formulario
  final _formKey = GlobalKey<FormState>();
  
  // Controladores para los campos de texto
  late TextEditingController _nombreCtrl;
  late TextEditingController _profesorCtrl;
  late TextEditingController _aulaCtrl;
  
  bool _esArt57 = false;
  Color _colorSeleccionado = Colors.blue;
  
  // Lista temporal para gestionar los horarios antes de guardar la materia
  List<Horario> _horariosAgregados = [];

  // Variables temporales para el selector de hora actual
  String _diaTemp = 'Lun';
  TimeOfDay _horaInicioTemp = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _horaFinTemp = const TimeOfDay(hour: 9, minute: 0);

  final List<String> diasSemana = const ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];
  final List<Color> coloresDisponibles = const [
    Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple, Colors.teal,
    Colors.pink, Colors.indigo, Colors.amber, Colors.brown, Colors.cyan, Colors.lime
  ];

  @override
  void initState() {
    super.initState();
    // Inicialización de controladores y carga de datos si es modo edición
    if (widget.materiaParaEditar != null) {
      final m = widget.materiaParaEditar!;
      _nombreCtrl = TextEditingController(text: m.nombre);
      _profesorCtrl = TextEditingController(text: m.profesor);
      _aulaCtrl = TextEditingController(text: m.aula);
      _esArt57 = m.esArticulo57;
      _colorSeleccionado = m.color;
      // Clonamos la lista para evitar modificar la original antes de guardar
      _horariosAgregados = List.from(m.horarios.map((h) => Horario(
        dia: h.dia, 
        inicioMinutos: h.inicioMinutos, 
        finMinutos: h.finMinutos
      )));
    } else {
      _nombreCtrl = TextEditingController();
      _profesorCtrl = TextEditingController();
      _aulaCtrl = TextEditingController();
    }
  }

  /// Agrega el horario seleccionado temporalmente a la lista de la materia.
  /// Valida que la hora fin sea mayor a inicio y que no choque con horarios propios.
  void _agregarHorarioALista() {
    int inicio = _horaInicioTemp.hour * 60 + _horaInicioTemp.minute;
    int fin = _horaFinTemp.hour * 60 + _horaFinTemp.minute;

    if (inicio >= fin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("La hora fin debe ser después del inicio"), backgroundColor: Colors.red)
      );
      return;
    }

    // Validación de conflictos internos (mismo día y solapamiento de horas)
    for (var h in _horariosAgregados) {
      if (h.dia == _diaTemp) {
        if (inicio < h.finMinutos && fin > h.inicioMinutos) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("¡Ya tienes un horario en este rango para este día!"), backgroundColor: Colors.red)
          );
          return;
        }
      }
    }

    setState(() {
      _horariosAgregados.add(Horario(dia: _diaTemp, inicioMinutos: inicio, finMinutos: fin));
    });
  }

  /// Elimina un horario de la lista temporal por índice.
  void _eliminarHorario(int index) {
    setState(() {
      _horariosAgregados.removeAt(index);
    });
  }

  /// Muestra el selector de hora nativo y actualiza el estado.
  Future<void> _seleccionarHora(bool esInicio) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: esInicio ? _horaInicioTemp : _horaFinTemp,
    );
    if (picked != null) {
      setState(() {
        if (esInicio) {
          _horaInicioTemp = picked;
        } else {
          _horaFinTemp = picked;
        }
      });
    }
  }

  /// Método principal de guardado.
  /// 1. Valida el formulario.
  /// 2. Crea el objeto Materia.
  /// 3. Verifica conflictos con OTRAS materias existentes.
  /// 4. Llama al Provider para persistir datos.
  void _guardar() {
    if (_formKey.currentState!.validate()) {
      if (_horariosAgregados.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Debes agregar al menos un horario"))
        );
        return;
      }

      final nuevaMateria = Materia(
        id: widget.materiaParaEditar?.id ?? DateTime.now().toString(),
        nombre: _nombreCtrl.text,
        profesor: _profesorCtrl.text,
        aula: _aulaCtrl.text,
        colorValue: _colorSeleccionado.value,
        horarios: _horariosAgregados,
        esArticulo57: _esArt57,
        // Mantenemos calificaciones previas si es edición
        p1: widget.materiaParaEditar?.parcial1,
        p2: widget.materiaParaEditar?.parcial2,
        notaExamenFinal: widget.materiaParaEditar?.notaExamenFinal,
      );

      final provider = Provider.of<MateriasProvider>(context, listen: false);
      
      // Filtramos para no comparar la materia con ella misma si estamos editando
      List<Materia> otrasMaterias = provider.materias.where((m) => m.id != nuevaMateria.id).toList();
      
      // Validación de choques externos
      for (var existente in otrasMaterias) {
        if (nuevaMateria.chocaCon(existente)) {
           ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("¡Conflicto de horario con ${existente.nombre}!"), 
              backgroundColor: Colors.red
            )
          );
          return;
        }
      }

      // Guardado final
      if (widget.materiaParaEditar != null) {
        provider.editarMateria(nuevaMateria);
      } else {
        provider.agregarMateria(nuevaMateria);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.materiaParaEditar != null ? "Editar Materia" : "Nueva Materia")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Campos de texto básicos
            TextFormField(
              controller: _nombreCtrl, 
              decoration: const InputDecoration(labelText: "Nombre Materia", border: OutlineInputBorder()), 
              validator: (v) => v!.isEmpty ? "Requerido" : null
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _profesorCtrl, 
              decoration: const InputDecoration(labelText: "Profesor", border: OutlineInputBorder()), 
              validator: (v) => v!.isEmpty ? "Requerido" : null
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _aulaCtrl, 
              decoration: const InputDecoration(labelText: "Aula / Salón", border: OutlineInputBorder()), 
              validator: (v) => v!.isEmpty ? "Requerido" : null
            ),
            const SizedBox(height: 25),
            
            // --- SECCIÓN DE HORARIOS ---
            const Text("Horarios de Clase", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // Widget selector de horario (Día + Inicio + Fin)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey[100], 
                borderRadius: BorderRadius.circular(10), 
                border: Border.all(color: Colors.grey.shade300)
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      DropdownButton<String>(
                        value: _diaTemp,
                        items: diasSemana.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                        onChanged: (v) => setState(() => _diaTemp = v!),
                      ),
                      InkWell(
                        onTap: () => _seleccionarHora(true), 
                        child: Chip(label: Text(_horaInicioTemp.format(context)))
                      ),
                      const Text("-"),
                      InkWell(
                        onTap: () => _seleccionarHora(false), 
                        child: Chip(label: Text(_horaFinTemp.format(context)))
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _agregarHorarioALista,
                    icon: const Icon(Icons.add),
                    label: const Text("Agregar este horario"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white, 
                      foregroundColor: Colors.blue, 
                      elevation: 0, 
                      side: const BorderSide(color: Colors.blue)
                    ),
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 10),
            
            // Visualización de horarios agregados
            if (_horariosAgregados.isEmpty)
              const Padding(
                padding: EdgeInsets.all(10), 
                child: Text("No hay horarios asignados", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
              ),
            
            ..._horariosAgregados.asMap().entries.map((entry) {
              int idx = entry.key;
              Horario h = entry.value;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 5),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(h.dia.substring(0,1)), 
                    backgroundColor: _colorSeleccionado.withOpacity(0.7), 
                    foregroundColor: Colors.white
                  ),
                  title: Text("${h.dia}: ${h.formatHora(h.inicioMinutos)} - ${h.formatHora(h.finMinutos)}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red), 
                    onPressed: () => _eliminarHorario(idx)
                  ),
                ),
              );
            }).toList(),

            const Divider(height: 40),
            
            // Opciones adicionales
            SwitchListTile(
              title: const Text("Es Artículo 57"), 
              subtitle: const Text("Sin derecho a extra"), 
              value: _esArt57, 
              onChanged: (v) => setState(() => _esArt57 = v)
            ),
            
            const SizedBox(height: 10),
            const Text("Color de la materia:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // Selector de color horizontal
            SingleChildScrollView(
              scrollDirection: Axis.horizontal, 
              child: Row(
                children: coloresDisponibles.map((c) => Padding(
                  padding: const EdgeInsets.only(right: 8), 
                  child: GestureDetector(
                    onTap: () => setState(() => _colorSeleccionado = c), 
                    child: CircleAvatar(
                      backgroundColor: c, 
                      child: _colorSeleccionado == c ? const Icon(Icons.check, color: Colors.white) : null
                    )
                  )
                )).toList()
              )
            ),
            
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity, 
              child: ElevatedButton(
                onPressed: _guardar, 
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(15)), 
                child: const Text("GUARDAR MATERIA")
              )
            )
          ],
        ),
      ),
    );
  }
}