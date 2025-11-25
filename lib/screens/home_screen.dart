import 'package:flutter/material.dart';
import 'agregar_materia_screen.dart';
import 'gestionar_materias_screen.dart';
import 'horario_screen.dart';
import 'lista_materias_screen.dart';

/// Pantalla principal de la aplicación "UniPlanner".
/// Actúa como el menú central de navegación hacia las distintas funcionalidades.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold provee la estructura básica visual de Material Design
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Color de fondo gris claro suave
      appBar: AppBar(
        title: const Text(
          "UniPlanner", 
          style: TextStyle(
            fontWeight: FontWeight.w800, 
            color: Colors.black87,
            fontSize: 24,
            letterSpacing: -0.5
          )
        ),
        backgroundColor: const Color(0xFFF5F7FA),
        elevation: 0, // Sin sombra para un look plano y moderno
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            const SizedBox(height: 10),
            
            // --- SECCIÓN DE NAVEGACIÓN (GRID DE TARJETAS) ---
            
            // Fila 1: Agregar y Gestionar Materias
            Row(
              children: [
                Expanded(
                  child: _buildActionCard(
                    context, 
                    "Agregar Materia", 
                    Icons.add_circle_outline_rounded, 
                    const Color(0xFF4facfe), // Azul Cian
                    const AgregarMateriaScreen()
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildActionCard(
                    context, 
                    "Gestionar Materias", 
                    Icons.dashboard_customize_rounded, 
                    const Color(0xFF667eea), // Morado
                    const GestionarMateriasScreen()
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            
            // Fila 2: Horario y Calificaciones
            Row(
              children: [
                Expanded(
                  child: _buildActionCard(
                    context, 
                    "Mi Horario", 
                    Icons.calendar_month_rounded, 
                    const Color(0xFFf093fb), // Rosa/Lila
                    const HorarioScreen()
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildActionCard(
                    context, 
                    "Calificaciones", 
                    Icons.calculate_rounded, 
                    const Color(0xFFfda085), // Naranja
                    const ListaMateriasScreen()
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // --- ELEMENTO DECORATIVO ---
            // Imagen de birrete con opacidad para dar estilo "Aesthetic"
            Opacity(
              opacity: 0.7,
              child: Image.network(
                "https://cdn-icons-png.flaticon.com/512/3330/3330314.png", 
                height: 160,
                // Builder para manejar errores de carga de imagen (ej. sin internet)
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.school, size: 100, color: Colors.grey);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget auxiliar para construir las tarjetas de menú uniformes.
  /// 
  /// [title]: Texto a mostrar.
  /// [icon]: Icono representativo.
  /// [color]: Color temático del botón.
  /// [page]: Pantalla de destino al hacer tap.
  Widget _buildActionCard(BuildContext context, String title, IconData icon, Color color, Widget page) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
      child: Container(
        height: 140, 
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(40), // Sombra suave del color del botón
              blurRadius: 15,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Círculo de fondo para el icono
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(30), 
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title, 
              textAlign: TextAlign.center, 
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 15,
                color: Colors.grey[800]
              )
            ),
          ],
        ),
      ),
    );
  }
}