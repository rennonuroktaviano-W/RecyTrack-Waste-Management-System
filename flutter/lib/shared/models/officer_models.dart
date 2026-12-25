import 'package:latlong2/latlong.dart';

/// Namanya sama dengan nilai status di database.
enum StopStatus { pending, done, problem }

class PickupStop {
  const PickupStop({
    required this.id,
    required this.address,
    required this.landmark,
    required this.resident,
    required this.area,
    required this.point,
    this.status = StopStatus.pending,
    this.problem,
  });

  final String id;
  final String address;
  final String landmark;
  final String resident;
  final String area;
  final LatLng point;
  final StopStatus status;
  final String? problem;
}

class WorkArea {
  const WorkArea(this.name, this.days);

  final String name;
  final String days;
}

class Officer {
  const Officer({required this.name, required this.areas, this.code});

  final String name;
  final String? code;
  final List<WorkArea> areas;
}

class OfficerNotice {
  const OfficerNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    this.stopId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String when;

  /// Rumah yang dibuka saat notifikasi diketuk.
  final String? stopId;
  final bool isRead;
}

/// Semua data yang dibutuhkan layar Petugas.
class OfficerData {
  const OfficerData({
    required this.officer,
    this.stops = const [],
    this.notices = const [],
  });

  final Officer officer;

  /// Sudah diurutkan sesuai rute.
  final List<PickupStop> stops;
  final List<OfficerNotice> notices;
}
