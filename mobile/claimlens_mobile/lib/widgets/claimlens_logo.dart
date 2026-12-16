// File purpose: Draws the ClaimLens logo directly in Flutter.

import 'package:flutter/material.dart';

// Defines the claim lens logo used in this part of the app.
class ClaimLensLogo extends StatelessWidget {
  const ClaimLensLogo({super.key, this.size = 64});
  final double size;
  // Build the visible layout from the current values and connect its user actions.
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox.square(
              dimension: size,
              child: CustomPaint(painter: const _LogoPainter()))));
}

// Defines the logo painter used in this part of the app.
class _LogoPainter extends CustomPainter {
  const _LogoPainter();
  // Draw the logo shapes on the available canvas.
  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Offset.zero & size, Radius.circular(side * .24)),
        Paint()..color = const Color(0xff006d77));
    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * .073
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(side * .438, side * .438), side * .214, white);
    canvas.drawLine(Offset(side * .625, side * .625),
        Offset(side * .802, side * .802), white);
    final mint = Paint()..color = const Color(0xff8de2d7);
    canvas.drawRect(
        Rect.fromCenter(
            center: Offset(side * .438, side * .438),
            width: side * .083,
            height: side * .23),
        mint);
    canvas.drawRect(
        Rect.fromCenter(
            center: Offset(side * .438, side * .438),
            width: side * .23,
            height: side * .083),
        mint);
  }

  // Keep the existing logo painting because its design does not change.
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
