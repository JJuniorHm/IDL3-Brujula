import 'dart:async';
import 'package:flutter_compass/flutter_compass.dart';
import '../modelo/compass_model.dart'; // Asegúrate que la ruta sea correcta

class BrujulaControlador {
  final BrujulaModelo modelo = BrujulaModelo();
  StreamSubscription<CompassEvent>? _suscripcion;

  void iniciarEscucha(void Function(BrujulaModelo) alActualizar) {
    _suscripcion = FlutterCompass.events?.listen((evento) {
      final heading = evento.heading;
      if (heading != null) {
        modelo.direccion = heading;
        alActualizar(modelo);
      }
    });
  }

  void detenerEscucha() {
    _suscripcion?.cancel();
    _suscripcion = null;
  }
}

