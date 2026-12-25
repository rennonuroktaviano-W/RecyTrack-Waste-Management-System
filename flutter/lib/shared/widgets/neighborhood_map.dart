import 'package:flutter/material.dart';

import '../../app/theme.dart';

class NeighborhoodPainter extends CustomPainter {
  const NeighborhoodPainter({
    this.verticalRoads = const [0.18, 0.64],
    this.firstRoadY = 90,
  });

  /// Posisi jalan tegak sebagai pecahan lebar peta.
  final List<double> verticalRoads;
  final double firstRoadY;

  static const _roofs = [
    Color(0xFFFFB59E),
    Color(0xFFFFE27A),
    Color(0xFF9EDBFF),
    Color(0xFFDDBBFF),
  ];
  static const _roadWidth = 18.0;
  static const blockHeight = 130.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.mapGround);
    final roadsX = [for (final road in verticalRoads) size.width * road];
    final roof = Paint();
    final tree = Paint()..color = const Color(0xFF3CCB82);
    var index = 0;
    bool nearRoad(double x) => roadsX.any((road) => (x - road).abs() < 24);

    for (var y = firstRoadY; y < size.height + blockHeight; y += blockHeight) {
      for (var x = 18.0; x < size.width; x += 34) {
        if (nearRoad(x)) continue;
        for (final top in [y - 42, y + 16]) {
          roof.color = _roofs[index++ % _roofs.length];
          canvas.drawRect(Rect.fromLTWH(x - 12, top, 24, 26), roof);
        }
      }
      for (var x = 24.0; x < size.width; x += 46) {
        if (nearRoad(x)) continue;
        canvas.drawCircle(Offset(x, y + blockHeight / 2), 7, tree);
      }
    }
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = _roadWidth;
    for (final x in roadsX) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), road);
    }
    for (var y = firstRoadY; y < size.height; y += blockHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), road);
    }
  }

  @override
  bool shouldRepaint(NeighborhoodPainter oldDelegate) =>
      oldDelegate.verticalRoads != verticalRoads ||
      oldDelegate.firstRoadY != firstRoadY;
}
