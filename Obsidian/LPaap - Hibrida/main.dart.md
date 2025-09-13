Tema y Router configurados

`import 'package:flutter/material.dart';  
import 'router.dart'; // Asegúrate de importar tu configuración de rutas  
  
void main() {  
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
        //Color principal  
        primaryColor: Colors.blue[700],  
        //Esquema completo de colores  
        colorScheme: ColorScheme.light(  
          primary: Colors.blue[700]!,  
          secondary: Colors.grey[600]!,  
          // Puedes añadir más colores aquí  
          surface: Colors.white,  
          background: Colors.grey[50], //deprecated  
          error: Colors.red[400]!,  
          onPrimary: Colors.white, // Color del texto sobre primary  
          onSecondary: Colors.white, // Color del texto sobre secondary  
        ),  
  
        //Estilo para AppBars  
        appBarTheme: AppBarTheme(  
          backgroundColor: Colors.blue[700],  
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
  
        //Estilo para botones  
        elevatedButtonTheme: ElevatedButtonThemeData(  
          style: ElevatedButton.styleFrom(  
            backgroundColor: Colors.blue[700],  
            foregroundColor: Colors.white,  
            shape: RoundedRectangleBorder(  
              borderRadius: BorderRadius.circular(8),  
            ),  
            padding: const EdgeInsets.symmetric(vertical: 16),  
          ),  
        ),  
        // // Estilo para campos de texto  
        //   inputDecorationTheme: InputDecorationTheme(        //     border: OutlineInputBorder(),        //     filled: true,        //   ),  
  
  
      ),  
    );  
  }  
}`