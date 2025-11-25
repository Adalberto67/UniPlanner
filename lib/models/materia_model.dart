import 'package:flutter/material.dart';

/// Estados posibles de una materia según el reglamento académico.
enum EstadoMateria { 
  cursando, 
  exento, 
  ordinarioPendiente, 
  ordinarioAprobado, 
  ordinarioReprobado, 
  extraordinarioPendiente, 
  extraordinarioAprobado, 
  recursamiento, 
  pendiente 
}

/// Representa un criterio de evaluación (ej. Tareas, Examen).
class Rubro {
  String nombre;
  double porcentaje; // Valor del rubro (0-100)
  double nota; // Calificación obtenida

  Rubro({
    required this.nombre, 
    required this.porcentaje, 
    this.nota = 0.0
  });

  // Convierte el objeto a un mapa JSON para persistencia.
  Map<String, dynamic> toJson() => {
    'nombre': nombre, 
    'porcentaje': porcentaje, 
    'nota': nota
  };

  // Crea una instancia desde un mapa JSON.
  factory Rubro.fromJson(Map<String, dynamic> json) {
    return Rubro(
      nombre: json['nombre'],
      porcentaje: (json['porcentaje'] as num).toDouble(),
      nota: (json['nota'] as num).toDouble(),
    );
  }
}

/// Gestiona la lista de rubros y el cálculo de calificación de un parcial.
class EvaluacionParcial {
  List<Rubro> rubros;
  
  EvaluacionParcial({List<Rubro>? rubros}) : this.rubros = rubros ?? [];

  /// Calcula la calificación total del parcial basada en los rubros ponderados.
  /// Normaliza notas en escala 0-100 a 0-10 automáticamente.
  double obtenerCalificacionTotal() {
    if (rubros.isEmpty) return 0.0;
    double total = 0.0;
    for (var rubro in rubros) {
      // Normalización: Si la nota es > 10, se asume escala 100.
      double notaNormalizada = rubro.nota > 10 ? rubro.nota : rubro.nota * 10;
      total += (notaNormalizada * rubro.porcentaje) / 100;
    }
    // Retorna el resultado en base 10.
    return total / 10.0; 
  }

  /// Indica si el parcial tiene rubros configurados.
  bool estaConfigurado() => rubros.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'rubros': rubros.map((r) => r.toJson()).toList()
  };

  factory EvaluacionParcial.fromJson(Map<String, dynamic> json) {
    var lista = json['rubros'] as List;
    return EvaluacionParcial(
      rubros: lista.map((i) => Rubro.fromJson(i)).toList()
    );
  }
}

/// Representa un bloque de horario para una materia.
class Horario {
  String dia; // Ej: "Lun", "Mar"
  int inicioMinutos; // Hora de inicio en minutos desde las 00:00
  int finMinutos; // Hora de fin en minutos desde las 00:00

  Horario({
    required this.dia, 
    required this.inicioMinutos, 
    required this.finMinutos
  });

  Map<String, dynamic> toJson() => {
    'dia': dia, 
    'inicioMinutos': inicioMinutos, 
    'finMinutos': finMinutos
  };

  factory Horario.fromJson(Map<String, dynamic> json) {
    return Horario(
      dia: json['dia'],
      inicioMinutos: json['inicioMinutos'],
      finMinutos: json['finMinutos'],
    );
  }

  /// Devuelve la hora en formato legible (HH:MM).
  String formatHora(int minutos) {
    final int hora = minutos ~/ 60;
    final int min = minutos % 60;
    final String h = hora.toString().padLeft(2, '0');
    final String m = min.toString().padLeft(2, '0');
    return "$h:$m";
  }

  @override
  String toString() => "$dia ${formatHora(inicioMinutos)} - ${formatHora(finMinutos)}";
}

/// Modelo principal que representa una asignatura escolar.
class Materia {
  String id;
  String nombre;
  String profesor;
  String aula;
  int colorValue; // Color almacenado como entero
  List<Horario> horarios;
  bool esArticulo57; // Bandera para reglas especiales de aprobación

  EvaluacionParcial parcial1;
  EvaluacionParcial parcial2;
  double? notaExamenFinal;

  Materia({
    required this.id,
    required this.nombre,
    required this.profesor,
    required this.aula,
    required this.colorValue,
    required this.horarios,
    this.esArticulo57 = false,
    EvaluacionParcial? p1,
    EvaluacionParcial? p2,
    this.notaExamenFinal,
  }) : parcial1 = p1 ?? EvaluacionParcial(),
       parcial2 = p2 ?? EvaluacionParcial();

  /// Devuelve el objeto Color a partir del valor entero almacenado.
  Color get color => Color(colorValue);

  /// Verifica si hay conflicto de horarios con otra materia.
  /// Retorna true si solapan en día y hora.
  bool chocaCon(Materia otra) {
    for (var miHorario in horarios) {
      for (var otroHorario in otra.horarios) {
        if (miHorario.dia == otroHorario.dia) {
          // Verifica solapamiento de rangos de tiempo
          if (miHorario.inicioMinutos < otroHorario.finMinutos && 
              miHorario.finMinutos > otroHorario.inicioMinutos) {
            return true;
          }
        }
      }
    }
    return false;
  }

  /// Calcula el promedio simple de los dos parciales en base 10.
  double get promedioParciales {
    double p1 = parcial1.obtenerCalificacionTotal();
    double p2 = parcial2.obtenerCalificacionTotal();
    return (p1 + p2) / 2;
  }

  /// Normaliza una nota a escala 0-10 (si es > 10, divide por 10).
  double _normalizar(double nota) {
    if (nota > 10.0) return nota / 10.0;
    return nota;
  }

  /// Determina el estado académico actual de la materia.
  EstadoMateria obtenerEstadoActual() {
    if (!parcial1.estaConfigurado() && !parcial2.estaConfigurado()) return EstadoMateria.pendiente;
    if (parcial1.estaConfigurado() && !parcial2.estaConfigurado()) return EstadoMateria.cursando;

    double prom = promedioParciales;

    // Regla: Artículo 57 (Sin derecho a extra)
    if (esArticulo57) {
      return prom >= 7.0 ? EstadoMateria.exento : EstadoMateria.recursamiento;
    }

    // Regla: Exención directa
    if (prom >= 9.0) return EstadoMateria.exento;

    // Regla: Ordinario (Promedio entre 7.0 y 8.99)
    if (prom >= 7.0 && prom < 9.0) {
      if (notaExamenFinal == null) return EstadoMateria.ordinarioPendiente;
      
      double finalReal = _normalizar(notaExamenFinal!);
      double promedioFinal = (prom * 2 + finalReal) / 3;

      return promedioFinal >= 7.0 ? EstadoMateria.ordinarioAprobado : EstadoMateria.ordinarioReprobado;
    }

    // Regla: Extraordinario (Promedio < 7.0)
    if (notaExamenFinal == null) return EstadoMateria.extraordinarioPendiente;
    
    double extraReal = _normalizar(notaExamenFinal!);
    return extraReal >= 7.0 ? EstadoMateria.extraordinarioAprobado : EstadoMateria.recursamiento; 
  }

  /// Genera un mensaje legible para el usuario según el estado actual.
  String obtenerMensajeEstado() {
    EstadoMateria estado = obtenerEstadoActual();
    
    switch (estado) {
      case EstadoMateria.pendiente: return "Calificación Pendiente";
      case EstadoMateria.cursando: return "Cursando Parcial 2";
      case EstadoMateria.exento: 
        if (esArticulo57) return "¡Felicidades! Aprobaste la materia.";
        return "¡Felicidades! Exentas la materia.";
      case EstadoMateria.ordinarioPendiente: return "Debes presentar Examen Final.";
      case EstadoMateria.ordinarioAprobado: return "¡Aprobaste en Ordinario!";
      case EstadoMateria.ordinarioReprobado: return "Reprobaste Ordinario. Vas a Extra.";
      case EstadoMateria.extraordinarioPendiente: return "Promedio bajo. Vas directo a Extraordinario.";
      case EstadoMateria.extraordinarioAprobado: return "¡Aprobaste en Extraordinario!";
      case EstadoMateria.recursamiento: 
        if (esArticulo57) return "Art. 57 Reprobado. Debes recursar.";
        return "Reprobado. Debes recursar la materia.";
    }
  }

  /// Genera el texto del promedio a mostrar (Parcial o Final) con formato correcto.
  String obtenerTextoPromedio() {
    double prom = promedioParciales;
    EstadoMateria estado = obtenerEstadoActual();
    String fmt(double n) => n.toStringAsFixed(2);

    if (notaExamenFinal == null) {
      return "Promedio Parciales: ${fmt(prom)}";
    }

    // En caso de Extraordinario, la nota final es la del examen.
    if (estado == EstadoMateria.extraordinarioAprobado || 
        estado == EstadoMateria.extraordinarioPendiente || 
        (estado == EstadoMateria.recursamiento && !esArticulo57 && prom < 7.0)) {
       return "Calificación Final (Extra): ${fmt(_normalizar(notaExamenFinal!))}";
    }

    // En caso de Ordinario, se calcula el promedio ponderado.
    if (estado == EstadoMateria.ordinarioAprobado || 
        estado == EstadoMateria.ordinarioReprobado || 
        (estado == EstadoMateria.recursamiento && !esArticulo57)) {
      double finalCalc = (prom * 2 + _normalizar(notaExamenFinal!)) / 3;
      return "Promedio Final: ${fmt(finalCalc)}";
    }

    return "Promedio Final: ${fmt(prom)}";
  }

  // Serialización a JSON
  Map<String, dynamic> toJson() => {
    'id': id, 
    'nombre': nombre, 
    'profesor': profesor, 
    'aula': aula, 
    'colorValue': colorValue,
    'horarios': horarios.map((h) => h.toJson()).toList(),
    'esArticulo57': esArticulo57, 
    'parcial1': parcial1.toJson(), 
    'parcial2': parcial2.toJson(), 
    'notaExamenFinal': notaExamenFinal,
  };

  // Deserialización desde JSON
  factory Materia.fromJson(Map<String, dynamic> json) {
    var listaH = json['horarios'] as List;
    return Materia(
      id: json['id'], 
      nombre: json['nombre'], 
      profesor: json['profesor'], 
      aula: json['aula'],
      colorValue: json['colorValue'], 
      horarios: listaH.map((h) => Horario.fromJson(h)).toList(),
      esArticulo57: json['esArticulo57'] ?? false, 
      p1: EvaluacionParcial.fromJson(json['parcial1']), 
      p2: EvaluacionParcial.fromJson(json['parcial2']),
      notaExamenFinal: (json['notaExamenFinal'] as num?)?.toDouble(),
    );
  }
}