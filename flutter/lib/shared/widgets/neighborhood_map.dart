import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../models/resident_models.dart';

/// Peta contoh yang digambar sendiri. Nanti diganti peta sungguhan.
class NeighborhoodMap extends StatelessWidget {
  const NeighborhoodMap({
    super.key,
    required this.pin,
    required this.onPinMoved,
  });

  final HomePin pin;
  final ValueChanged<HomePin> onPinMoved;

  static const _pinSize = 52.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Semantics(
          label: 'Peta. Ketuk untuk memindahkan titik rumah',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => onPinMoved(
              HomePin(
                (details.localPosition.dx / size.width).clamp(0.0, 1.0),
                (details.localPosition.dy / size.height).clamp(0.0, 1.0),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: ClipRect(
                    child: CustomPaint(painter: const NeighborhoodPainter()),
                  ),
                ),
                Positioned(
                  left: pin.x * size.width - _pinSize / 2,
                  top: pin.y * size.height - _pinSize,
                  child: const _Pin(size: _pinSize),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.topCenter,
      children: [
        Icon(Icons.location_on, size: size, color: AppColors.ink),
        Positioned(
          top: 4,
          child: Icon(
            Icons.location_on,
            size: size - 9,
            color: AppColors.orange,
          ),
        ),
        Positioned(
          top: 11,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: AppColors.ink,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.home, size: 14, color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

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
