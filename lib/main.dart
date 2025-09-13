import 'package:flutter/material.dart';
import 'router.dart'; // Asegúrate de importar tu configuración de rutas
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // archivo generado automaticamente

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try{
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e){
    debugPrint('Error initializing Firebase: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Mi App Híbrida',
      debugShowCheckedModeBanner: false,
      routerConfig: router, // Tu configuración de GoRouter
      theme: ThemeData(
        primaryColor: Colors.blue[900],
        colorScheme: ColorScheme.light(
          primary: Colors.blue[900]!,
          secondary: Colors.grey[600]!,
          // Puedes añadir más colores aquí
          surface: Colors.white,
          background: Colors.grey[50],
          error: Colors.red[400]!,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue[900],
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[900],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        // Puedes añadir más customizaciones aquí
      ),
    );
  }
}