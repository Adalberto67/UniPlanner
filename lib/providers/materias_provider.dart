import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/materia_model.dart';

/// ViewModel principal que gestiona el estado de las materias y la lógica de negocio.
/// Implementa ChangeNotifier para notificar a la UI sobre cambios en los datos.
class MateriasProvider with ChangeNotifier {
  /// Lista privada de materias en memoria.
  List<Materia> _materias = [];

  /// Getter público para acceder a la lista de materias (encapsulamiento).
  List<Materia> get materias => _materias;

  MateriasProvider() {
    cargarDatos(); // Inicializa la carga asíncrona al instanciar el provider.
  }

  // --- PERSISTENCIA DE DATOS (SharedPreferences) ---

  /// Recupera la lista de materias almacenada localmente en el dispositivo.
  Future<void> cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    final String? materiasJson = prefs.getString('materias_data');
    if (materiasJson != null) {
      // Deserialización: JSON String -> List<dynamic> -> List<Materia>
      final List<dynamic> datosDecodificados = json.decode(materiasJson);
      _materias = datosDecodificados.map((item) => Materia.fromJson(item)).toList();
      
      // Notifica a los widgets escuchas (Listeners) para actualizar la UI.
      notifyListeners();
    }
  }

  /// Guarda el estado actual de la lista de materias en el almacenamiento local.
  Future<void> guardarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    // Serialización: List<Materia> -> JSON String
    final String datosCodificados = json.encode(_materias.map((m) => m.toJson()).toList());
    await prefs.setString('materias_data', datosCodificados);
  }

  // --- ACCIONES CRUD (Create, Read, Update, Delete) ---

  /// Añade una nueva materia a la lista y persiste los cambios.
  void agregarMateria(Materia nuevaMateria) {
    _materias.add(nuevaMateria);
    guardarDatos();
    notifyListeners();
  }

  /// Actualiza una materia existente buscando por su ID único.
  void editarMateria(Materia materiaEditada) {
    int index = _materias.indexWhere((m) => m.id == materiaEditada.id);
    if (index != -1) {
      _materias[index] = materiaEditada;
      guardarDatos();
      notifyListeners();
    }
  }

  /// Elimina una materia de la lista mediante su ID.
  void eliminarMateria(String id) {
    _materias.removeWhere((m) => m.id == id);
    guardarDatos();
    notifyListeners();
  }

  // --- LÓGICA DE CALIFICACIONES ---

  /// Actualiza los rubros y notas de un parcial específico (1 o 2).
  /// [numParcial] debe ser 1 o 2.
  void actualizarParcial(String materiaId, int numParcial, List<Rubro> nuevosRubros) {
    int index = _materias.indexWhere((m) => m.id == materiaId);
    if (index != -1) {
      if (numParcial == 1) {
        _materias[index].parcial1.rubros = nuevosRubros;
      } else {
        _materias[index].parcial2.rubros = nuevosRubros;
      }
      guardarDatos();
      notifyListeners(); // Esencial para refrescar cálculos en tiempo real.
    }
  }
  
  /// Establece o actualiza la calificación del examen final/extraordinario.
  void actualizarFinal(String materiaId, double? nota) {
     int index = _materias.indexWhere((m) => m.id == materiaId);
     if(index != -1) {
       _materias[index].notaExamenFinal = nota;
       guardarDatos();
       notifyListeners();
     }
  }
}