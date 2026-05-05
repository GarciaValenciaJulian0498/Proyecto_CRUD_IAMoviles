import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'auth_screen.dart';
import 'home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Definimos los colores para reutilizar
  static const Color fondoRosaClaro = Color(0xFFFFF0F5); // LavenderBlush
  static const Color azulCian = Color(0xFF00CED1); // DarkCyan

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Agencia IAmoviles',
      theme: ThemeData(
        useMaterial3: true,
        // Configuración global del fondo
        scaffoldBackgroundColor: fondoRosaClaro,
        
        // Configuración global de la AppBar (Encabezados)
        appBarTheme: const AppBarTheme(
          backgroundColor: azulCian,
          foregroundColor: Colors.white, // Color del texto e iconos
          centerTitle: true,
          elevation: 4,
        ),
        
        // Color principal para botones y acentos
        colorScheme: ColorScheme.fromSeed(seedColor: azulCian).copyWith(
          primary: azulCian,
          secondary: azulCian,
        ),
        
        // Estilo de los textos input
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: azulCian, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}