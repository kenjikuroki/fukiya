import 'package:flutter/material.dart';

class FukiyaTargetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Fukiya Target (Sports Wellness Fukiya)
    // 4 Zones:
    // 1. Center White (7 pts): 6cm diameter
    // 2. Red (5 pts): 12cm diameter
    // 3. White (3 pts): 18cm diameter
    // 4. Black (1 pt): 24cm diameter (Outer edge)
    
    // Ratios relative to max radius (12.0cm)
    // - Black (1pt): 1.0
    // - White (3pts): 0.75
    // - Red (5pts): 0.50
    // - Center White (7pts): 0.25
    
    final paint = Paint()..style = PaintingStyle.fill;
    
    // 1. Black Area (Outer) - covers everything initially
    paint.color = Colors.black;
    canvas.drawCircle(center, radius, paint); // 100% radius

    // 2. White Area (3rd ring)
    paint.color = Colors.white;
    canvas.drawCircle(center, radius * 0.75, paint);

    // 3. Red Area (2nd ring)
    paint.color = const Color(0xFFD32F2F); // Standard Red
    canvas.drawCircle(center, radius * 0.50, paint);

    // 4. Center White Area (1st ring)
    paint.color = Colors.white;
    canvas.drawCircle(center, radius * 0.25, paint);

    // 5. Center Black Dot (Bullseye)
    // Based on visual reference, it's small, roughly 1/3 of the center white radius
    paint.color = Colors.black;
    canvas.drawCircle(center, radius * 0.08, paint);
    
    // Optional: Draw thin black outlines for definition if white-on-white happens?
    // In this specific target, White(Center) touches Red, Red touches White, White touches Black.
    // So there is always contrast boundary. No extra stroke needed.
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
