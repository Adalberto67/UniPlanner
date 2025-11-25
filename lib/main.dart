import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/materias_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(MyApp());
}

/// Widget raíz de la aplicación.
/// Configura el proveedor de estado global, el tema visual y la ruta inicial.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider permite inyectar múltiples dependencias si la app crece en el futuro.
    return MultiProvider(
      providers: [
        // Inicializa el MateriasProvider para gestionar el estado de las materias en toda la app.
        ChangeNotifierProvider(create: (_) => MateriasProvider()),
      ],
      child: MaterialApp(
        title: 'Gestor Universitario', 
        debugShowCheckedModeBanner: false, 
        
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true, 
          scaffoldBackgroundColor: Colors.grey[50], 
          
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black, 
            elevation: 0, 
          ),
        ),
        
        // Pantalla inicial que se muestra al abrir la aplicación.
        home: const HomeScreen(),
      ),
    );
  }
}