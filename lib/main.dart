import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';   // ← ESTE IMPORT FALTABA
import 'vista/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de Calidad del Aire',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // ✅ Localizaciones en español (Colombia)
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'CO'), // Español Colombia
        Locale('es'),        // Español general
        Locale('en'),        // Inglés como respaldo
      ],
      home: const HomeScreen(),
    );
  }
}