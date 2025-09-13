import 'package:flutter/material.dart';
import 'dart:math';
import '../controlador/compass_controller.dart';
import '../modelo/compass_model.dart';

class BrujulaVista extends StatefulWidget {
  const BrujulaVista({super.key});

  @override
  State<BrujulaVista> createState() => _BrujulaVistaEstado();
}

// ANIMACION DE LA RUEDA
class _BrujulaVistaEstado extends State<BrujulaVista> {
  final BrujulaControlador _controlador = BrujulaControlador();
  double _direccion = 0.0;
  double _ultimaDireccion = 0.0;

  double _calcularDireccionTween(double oldDir, double newDir) {
    double diff = (newDir - oldDir) % 360;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return oldDir + diff;
  }

  // FUNCIONALIDAD DE LA RUEDA
  @override
  void initState() {
    super.initState();
    _controlador.iniciarEscucha((BrujulaModelo modelo) {
      setState(() {
        double nuevaDireccion = (modelo.direccion % 360 + 360) % 360;
        double direccionTween = _calcularDireccionTween(_ultimaDireccion, nuevaDireccion);
        _direccion = (direccionTween % 360 + 360) % 360; // 🔥 siempre entre 0 y 360
        _ultimaDireccion = _direccion;
      });
    });
  }

  @override
  void dispose() {
    _controlador.detenerEscucha();
    super.dispose();
  }

  String _getCardinal(double grados) {
    if (grados >= 337.5 || grados < 22.5) return "N";
    if (grados >= 22.5 && grados < 67.5) return "NE";
    if (grados >= 67.5 && grados < 112.5) return "E";
    if (grados >= 112.5 && grados < 157.5) return "SE";
    if (grados >= 157.5 && grados < 202.5) return "S";
    if (grados >= 202.5 && grados < 247.5) return "SO";
    if (grados >= 247.5 && grados < 292.5) return "O";
    return "NO";
  }


  // ANIMACION DE LA RUEDA
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: _direccion),
              duration: const Duration(milliseconds: 300),
              builder: (context, value, child) {
                return Transform.rotate(
                  angle: value * pi / 180,
                  child: child,
                );
              },
              child: CustomPaint(
                size: const Size(320, 320),
                painter: _CompassWheelPainter(),
              ),
            ),

            // AGUJA ESTATICA
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),

            // BURBUJA
            Positioned(
              bottom: 130,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: Colors.red, width: 1),
                ),
                child: Text(
                  "${_direccion.toStringAsFixed(0)}° ${_getCardinal(_direccion)}", // 🔥 grados + punto cardinal
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DIBUJO DE RUEDA
class _CompassWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final circlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = Colors.blue;

    canvas.drawCircle(center, radius, circlePaint);

    for (int i = 0; i < 360; i += 10) {
      final angle = i * pi / 180;
      final start = Offset(center.dx + (radius - 12) * cos(angle), center.dy + (radius - 12) * sin(angle));
      final end = Offset(center.dx + radius * cos(angle), center.dy + radius * sin(angle));
      final paint = Paint()
        ..strokeWidth = (i % 30 == 0) ? 3 : 1
        ..color = Colors.white;
      canvas.drawLine(start, end, paint);

      if (i % 30 == 0) {
        final textPos = Offset(center.dx + (radius - 25) * cos(angle), center.dy + (radius - 25) * sin(angle));
        final tp = TextPainter(
          text: TextSpan(text: "$i", style: const TextStyle(fontSize: 11, color: Colors.white70)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(textPos.dx - tp.width / 2, textPos.dy - tp.height / 2));
      }
    }


    // CARDINALES
    _drawText(canvas, center, radius, "N", 270, Colors.redAccent, 20);
    _drawText(canvas, center, radius, "E", 0, Colors.white, 18);
    _drawText(canvas, center, radius, "S", 90, Colors.lightBlue, 20);
    _drawText(canvas, center, radius, "O", 180, Colors.white, 20);
    _drawText(canvas, center, radius, "NE", 315, Colors.white70, 14);
    _drawText(canvas, center, radius, "SE", 45, Colors.white70, 14);
    _drawText(canvas, center, radius, "SO", 135, Colors.white70, 14);
    _drawText(canvas, center, radius, "NO", 225, Colors.white70, 14);
  }

  void _drawText(Canvas canvas, Offset center, double radius, String text, double angleDeg, Color color, double fontSize) {
    final angle = angleDeg * pi / 180;
    final pos = Offset(center.dx + (radius - 40) * cos(angle), center.dy + (radius - 40) * sin(angle));
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: fontSize, color: color, fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
