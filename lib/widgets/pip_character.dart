import 'package:flutter/material.dart';

class PipCharacter extends StatelessWidget {
  final bool isHappy;
  final bool isPlaying;
  final double size;

  const PipCharacter({
    super.key,
    this.isHappy = false,
    this.isPlaying = false,
    this.size = 110,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PipPainter(isHappy: isHappy, isPlaying: isPlaying),
      ),
    );
  }
}

class _PipPainter extends CustomPainter {
  final bool isHappy;
  final bool isPlaying;

  _PipPainter({required this.isHappy, required this.isPlaying});

  final _ink = const Color(0xFF1A1008);
  final _cream = const Color(0xFFFAF6E9);
  final _red = const Color(0xFFE63329);

  Paint get _fill => Paint()
    ..color = _cream
    ..style = PaintingStyle.fill;

  Paint get _stroke => Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint get _thickStroke => Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --- BODY ---
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.50, w * 0.56, h * 0.40),
      const Radius.circular(10),
    );
    canvas.drawRRect(bodyRect, _fill);
    canvas.drawRRect(bodyRect, _thickStroke);

    // Tummy panel
    final panelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.33, h * 0.57, w * 0.34, h * 0.22),
      const Radius.circular(6),
    );
    canvas.drawRRect(panelRect, _fill);
    canvas.drawRRect(panelRect, _stroke);

    // Bolts on tummy
    _drawBolt(canvas, Offset(w * 0.38, h * 0.62), 3.5);
    _drawBolt(canvas, Offset(w * 0.62, h * 0.62), 3.5);
    _drawBolt(canvas, Offset(w * 0.38, h * 0.74), 3.5);
    _drawBolt(canvas, Offset(w * 0.62, h * 0.74), 3.5);

    // --- HEAD ---
    final headRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.10, w * 0.64, h * 0.44),
      const Radius.circular(14),
    );
    canvas.drawRRect(headRect, _fill);
    canvas.drawRRect(headRect, _thickStroke);

    // --- ANTENNA ---
    canvas.drawLine(
      Offset(w * 0.50, h * 0.10),
      Offset(w * 0.50, h * 0.03),
      _stroke,
    );
    // Antenna ball
    final antPaint = Paint()
      ..color = isPlaying ? _red : _ink
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.03), 4.5, antPaint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.03), 4.5, _stroke);

    // --- EYES ---
    _drawEye(canvas, Offset(w * 0.36, h * 0.28), w * 0.10);
    _drawEye(canvas, Offset(w * 0.64, h * 0.28), w * 0.10);

    // --- MOUTH ---
    if (isHappy) {
      // Big smile
      final smilePath = Path()
        ..moveTo(w * 0.34, h * 0.42)
        ..quadraticBezierTo(w * 0.50, h * 0.54, w * 0.66, h * 0.42);
      canvas.drawPath(smilePath, _thickStroke);
      // Teeth
      canvas.drawLine(Offset(w * 0.46, h * 0.44), Offset(w * 0.46, h * 0.49), _stroke);
      canvas.drawLine(Offset(w * 0.54, h * 0.44), Offset(w * 0.54, h * 0.49), _stroke);
    } else {
      // Neutral smile
      final smilePath = Path()
        ..moveTo(w * 0.36, h * 0.43)
        ..quadraticBezierTo(w * 0.50, h * 0.51, w * 0.64, h * 0.43);
      canvas.drawPath(smilePath, _stroke);
    }

    // --- ARMS ---
    // Left arm
    final leftArm = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.04, h * 0.53, w * 0.19, h * 0.11),
      const Radius.circular(6),
    );
    canvas.drawRRect(leftArm, _fill);
    canvas.drawRRect(leftArm, _thickStroke);

    // Right arm
    final rightArm = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.77, h * 0.53, w * 0.19, h * 0.11),
      const Radius.circular(6),
    );
    canvas.drawRRect(rightArm, _fill);
    canvas.drawRRect(rightArm, _thickStroke);

    // --- FEET ---
    final leftFoot = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.25, h * 0.87, w * 0.20, h * 0.10),
      const Radius.circular(5),
    );
    canvas.drawRRect(leftFoot, _fill);
    canvas.drawRRect(leftFoot, _thickStroke);

    final rightFoot = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.55, h * 0.87, w * 0.20, h * 0.10),
      const Radius.circular(5),
    );
    canvas.drawRRect(rightFoot, _fill);
    canvas.drawRRect(rightFoot, _thickStroke);

    // Hatch lines on body (sketch texture)
    final hatchPaint = Paint()
      ..color = _ink.withOpacity(0.08)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    for (double i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(w * 0.25 + i * 8, h * 0.52),
        Offset(w * 0.25 + i * 8, h * 0.88),
        hatchPaint,
      );
    }
  }

  void _drawEye(Canvas canvas, Offset center, double radius) {
    // White of eye
    canvas.drawCircle(center, radius, _fill);
    canvas.drawCircle(center, radius, _stroke);
    // Pupil
    canvas.drawCircle(
      Offset(center.dx + radius * 0.15, center.dy),
      radius * 0.48,
      Paint()..color = _ink,
    );
    // Shine
    canvas.drawCircle(
      Offset(center.dx + radius * 0.25, center.dy - radius * 0.28),
      radius * 0.18,
      Paint()..color = Colors.white,
    );
  }

  void _drawBolt(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(center, radius, _fill);
    canvas.drawCircle(center, radius, _stroke);
    // X inside bolt
    canvas.drawLine(
      Offset(center.dx - 1.5, center.dy - 1.5),
      Offset(center.dx + 1.5, center.dy + 1.5),
      _stroke..strokeWidth = 1.2,
    );
    canvas.drawLine(
      Offset(center.dx + 1.5, center.dy - 1.5),
      Offset(center.dx - 1.5, center.dy + 1.5),
      _stroke..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_PipPainter old) =>
      old.isHappy != isHappy || old.isPlaying != isPlaying;
}