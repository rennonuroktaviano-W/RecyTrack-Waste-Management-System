import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/models/officer_models.dart';
import '../../../shared/widgets/illustration.dart';
import '../../../shared/widgets/neighborhood_map.dart';
import '../officer_controller.dart';
import 'stop_marker.dart';

/// Peta contoh dengan titik angkut dan jalur ke rumah terpilih.
class RouteMap extends StatelessWidget {
  const RouteMap({super.key, required this.controller});

  final OfficerController controller;

  static const _verticalRoads = [0.15, 0.55, 0.9];
  static const _firstRoadY = 64.0;
  static const _houseOffset = 29.0;
  static const _mapHeight = 430.0;
  static const _touchSize = 48.0;
  static const _truckSize = 46.0;

  static double _roadY(int road) =>
      _firstRoadY + road * NeighborhoodPainter.blockHeight;

  static double _stopY(PickupStop stop) =>
      _roadY(stop.road) + (stop.isAboveRoad ? -_houseOffset : _houseOffset);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final truck = Offset(width * _verticalRoads[1], _roadY(1));
        final target = controller.selected;
        final isFinished = controller.step == OfficerStep.finished;
        return SingleChildScrollView(
          child: SizedBox(
            height: math.max(_mapHeight, constraints.maxHeight),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: ClipRect(
                    child: CustomPaint(
                      painter: NeighborhoodPainter(
                        verticalRoads: _verticalRoads,
                        firstRoadY: _firstRoadY,
                      ),
                    ),
                  ),
                ),
                for (final (index, name) in controller.roads.indexed)
                  Positioned(
                    left: width * 0.27,
                    top: _roadY(index) - 8,
                    child: Text(
                      name,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 16 / 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (!isFinished)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RoutePainter(
                        from: truck,
                        roadY: _roadY(target.road),
                        to: Offset(width * target.x, _stopY(target)),
                      ),
                    ),
                  ),
                Positioned(
                  left: truck.dx - _truckSize / 2,
                  top: truck.dy - _truckSize / 2,
                  child: Semantics(
                    label: 'Posisi kamu',
                    child: Container(
                      width: _truckSize,
                      height: _truckSize,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.yellow,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.ink, width: 3),
                      ),
                      child: Illustration.truck.image(),
                    ),
                  ),
                ),
                for (final (index, stop) in controller.stops.indexed)
                  _pin(index, stop, width, isFinished),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _pin(int index, PickupStop stop, double width, bool isFinished) {
    final isSelected = index == controller.selectedIndex && !isFinished;
    return Positioned(
      left: width * stop.x - _touchSize / 2,
      top: _stopY(stop) - _touchSize / 2,
      width: _touchSize,
      height: _touchSize,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '${stop.address}, ${stopStatusLabel(stop.status)}',
        excludeSemantics: true,
        onTap: () => controller.select(index),
        child: GestureDetector(
          key: Key('pin-$index'),
          behavior: HitTestBehavior.opaque,
          onTap: () => controller.select(index),
          child: Center(
            child: StopMarker(
              number: index + 1,
              status: stop.status,
              isSelected: isSelected,
              size: isSelected ? 42 : 32,
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.from,
    required this.roadY,
    required this.to,
  });

  final Offset from;
  final double roadY;
  final Offset to;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(from.dx, from.dy)
        ..lineTo(from.dx, roadY)
        ..lineTo(to.dx, roadY)
        ..lineTo(to.dx, to.dy),
      Paint()
        ..color = AppColors.blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.roadY != roadY ||
      oldDelegate.to != to;
}
