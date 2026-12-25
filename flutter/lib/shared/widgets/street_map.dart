import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../app/theme.dart';
import 'motion.dart';

/// Peta OpenStreetMap beserta atribusinya.
class StreetMap extends StatelessWidget {
  const StreetMap({
    super.key,
    required this.options,
    this.controller,
    this.layers = const [],
  });

  final MapOptions options;
  final MapController? controller;
  final List<Widget> layers;

  static const maxZoom = 19.0;

  /// Dimatikan di tes supaya tidak mengunduh gambar peta.
  @visibleForTesting
  static bool loadTiles = true;

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: controller,
    options: options,
    children: [
      if (loadTiles)
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.recytrack.recytrack',
          maxZoom: maxZoom,
        ),
      ...layers,
      const Align(
        alignment: Alignment.bottomLeft,
        child: ColoredBox(
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text(
              '© OpenStreetMap',
              textScaler: TextScaler.noScaling,
              style: TextStyle(fontSize: 11, color: AppColors.ink),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Peta untuk menandai titik rumah dengan ketukan. Selama peta masih jauh,
/// ketukan memperbesar peta dulu.
class HomePointMap extends StatelessWidget {
  const HomePointMap({
    super.key,
    required this.controller,
    required this.point,
    required this.onPointChanged,
  });

  final MapController controller;
  final LatLng? point;
  final ValueChanged<LatLng> onPointChanged;

  static const _indonesia = LatLng(-2.5, 118);
  static const _pinSize = 52.0;

  /// Di bawah ini satu ketukan bisa meleset puluhan meter atau lebih.
  static const _minPinZoom = 16.0;
  static const _zoomStep = 4.0;

  void _handleTap(LatLng value) {
    final zoom = controller.camera.zoom;
    if (zoom < _minPinZoom) {
      controller.move(value, zoom + _zoomStep);
    } else {
      onPointChanged(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final point = this.point;
    return Semantics(
      label: 'Peta. Ketuk untuk menandai titik rumah',
      child: StreetMap(
        controller: controller,
        options: MapOptions(
          initialCenter: point ?? _indonesia,
          initialZoom: point == null ? 4 : 18,
          maxZoom: StreetMap.maxZoom,
          backgroundColor: AppColors.mapGround,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
          onTap: (_, value) => _handleTap(value),
        ),
        layers: [
          if (point != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: _pinSize,
                  height: _pinSize,
                  alignment: Alignment.topCenter,
                  // Pin jatuh lagi setiap titiknya dipindah.
                  child: Entrance(
                    key: ValueKey(point),
                    offset: const Offset(0, -60),
                    curve: Curves.bounceOut,
                    child: const _Pin(size: _pinSize),
                  ),
                ),
              ],
            ),
        ],
      ),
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
