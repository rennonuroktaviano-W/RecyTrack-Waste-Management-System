import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../app/theme.dart';
import '../../../core/location.dart';
import '../../../shared/models/officer_models.dart';
import '../../../shared/run_action.dart';
import '../../../shared/widgets/illustration.dart';
import '../../../shared/widgets/motion.dart';
import '../../../shared/widgets/street_map.dart';
import '../officer_controller.dart';
import 'stop_marker.dart';

/// Peta semua titik angkut hari ini dan posisi petugas.
class RouteMap extends StatefulWidget {
  const RouteMap({super.key, required this.controller});

  final OfficerController controller;

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  static const _touchSize = 48.0;

  final _mapController = MapController();
  LatLng? _position;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _showPosition() => runAction(context, () async {
    final position = await currentLocation();
    if (!mounted) return;
    setState(() => _position = position);
    _mapController.move(position, 17);
  });

  /// Kamera awal yang memuat semua titik. Tidak memakai `initialCameraFit`,
  /// karena posisinya baru berpindah setelah peta tampil dan gambar jalan di
  /// posisi baru tidak ikut dimuat.
  static MapCamera _fitCamera(List<PickupStop> stops, Size size) =>
      CameraFit.coordinates(
        coordinates: [for (final stop in stops) stop.point],
        padding: const EdgeInsets.all(44),
        maxZoom: 17,
      ).fit(
        MapCamera(
          crs: const Epsg3857(),
          center: stops.first.point,
          zoom: 17,
          rotation: 0,
          nonRotatedSize: size,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final stops = widget.controller.stops;
    if (stops.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (_, constraints) =>
          _map(stops, _fitCamera(stops, constraints.biggest)),
    );
  }

  Widget _map(List<PickupStop> stops, MapCamera initialCamera) {
    final selected = widget.controller.selected;
    return Stack(
      children: [
        StreetMap(
          // Bingkai ulang hanya jika titik rutenya berganti.
          key: ValueKey(Object.hashAll(stops.map((stop) => stop.point))),
          controller: _mapController,
          options: MapOptions(
            initialCenter: initialCamera.center,
            initialZoom: initialCamera.zoom,
            maxZoom: StreetMap.maxZoom,
            backgroundColor: AppColors.mapGround,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          layers: [
            MarkerLayer(
              markers: [
                for (final (index, stop) in stops.indexed)
                  if (stop.id != selected?.id) _pin(index, stop, false),
                // Digambar terakhir supaya tidak tertutup titik lain.
                for (final (index, stop) in stops.indexed)
                  if (stop.id == selected?.id) _pin(index, stop, true),
                if (_position case final position?)
                  Marker(
                    point: position,
                    width: 46,
                    height: 46,
                    child: const IgnorePointer(
                      child: Entrance.pop(child: _TruckMarker()),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          right: 12,
          top: 12,
          child: IconButton.filled(
            onPressed: _showPosition,
            tooltip: 'Posisi saya',
            icon: const Icon(Icons.my_location),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.ink,
              fixedSize: const Size.square(48),
            ),
          ),
        ),
      ],
    );
  }

  Marker _pin(int index, PickupStop stop, bool isSelected) => Marker(
    key: ValueKey(stop.id),
    point: stop.point,
    width: _touchSize,
    height: _touchSize,
    child: Semantics(
      button: true,
      selected: isSelected,
      label: '${stop.address}, ${stopStatusLabel(stop.status)}',
      excludeSemantics: true,
      onTap: () => widget.controller.select(stop),
      child: GestureDetector(
        key: Key('pin-${stop.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.controller.select(stop),
        child: Center(
          child: Entrance.pop(
            index: index,
            child: StopMarker(
              number: index + 1,
              status: stop.status,
              isSelected: isSelected,
              size: isSelected ? 42 : 32,
            ),
          ),
        ),
      ),
    ),
  );
}

class _TruckMarker extends StatelessWidget {
  const _TruckMarker();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Posisi kamu',
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 3),
      ),
      child: Illustration.truck.image(),
    ),
  );
}
