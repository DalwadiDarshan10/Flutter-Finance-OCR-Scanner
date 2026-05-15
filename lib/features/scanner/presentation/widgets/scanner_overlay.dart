import 'package:flutter/material.dart';

class ScannerOverlayPainter extends CustomPainter {
  final Rect scanWindow;

  ScannerOverlayPainter({required this.scanWindow});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw background with semi-transparent overlay
    final backgroundPaint = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.fill;

    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final cutoutPath = Path()
      ..addRRect(RRect.fromRectAndRadius(scanWindow, const Radius.circular(16)));

    final overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    canvas.drawPath(overlayPath, backgroundPaint);

    // Draw animated corners
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    const cornerLength = 30.0;

    // Top Left
    canvas.drawLine(scanWindow.topLeft, scanWindow.topLeft + const Offset(cornerLength, 0), cornerPaint);
    canvas.drawLine(scanWindow.topLeft, scanWindow.topLeft + const Offset(0, cornerLength), cornerPaint);

    // Top Right
    canvas.drawLine(scanWindow.topRight, scanWindow.topRight + const Offset(-cornerLength, 0), cornerPaint);
    canvas.drawLine(scanWindow.topRight, scanWindow.topRight + const Offset(0, cornerLength), cornerPaint);

    // Bottom Left
    canvas.drawLine(scanWindow.bottomLeft, scanWindow.bottomLeft + const Offset(cornerLength, 0), cornerPaint);
    canvas.drawLine(scanWindow.bottomLeft, scanWindow.bottomLeft + const Offset(0, -cornerLength), cornerPaint);

    // Bottom Right
    canvas.drawLine(scanWindow.bottomRight, scanWindow.bottomRight + const Offset(-cornerLength, 0), cornerPaint);
    canvas.drawLine(scanWindow.bottomRight, scanWindow.bottomRight + const Offset(0, -cornerLength), cornerPaint);
  }

  @override
  bool shouldRepaint(ScannerOverlayPainter oldDelegate) {
    return oldDelegate.scanWindow != scanWindow;
  }
}
