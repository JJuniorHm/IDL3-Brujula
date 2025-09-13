import 'package:flutter/material.dart';
import 'vista/view_compass.dart';

void main() {
  runApp(const MiApp());
}

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brújula MVC',
      debugShowCheckedModeBanner: false,
      home: const BrujulaVista(),
    );
  }
}
