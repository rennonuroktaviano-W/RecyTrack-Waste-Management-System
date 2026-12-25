import 'dart:typed_data';

import 'package:latlong2/latlong.dart';
import 'package:recytrack/core/app_failure.dart';
import 'package:recytrack/services/officer_repository.dart';
import 'package:recytrack/shared/models/officer_models.dart';

/// Rute berisi empat rumah: selesai, bermasalah, lalu dua yang belum.
class FakeOfficerRepository implements OfficerRepository {
  FakeOfficerRepository({this.houseCount = 4});

  final int houseCount;
  bool isOffline = false;
  bool isNoticeRead = false;

  final Map<String, (StopStatus, String?)> status = {
    'a': (StopStatus.done, null),
    'b': (StopStatus.problem, 'Pagar terkunci'),
    'c': (StopStatus.pending, null),
    'd': (StopStatus.pending, null),
  };

  @override
  Future<OfficerData> load() async => OfficerData(
    officer: const Officer(
      name: 'Pak Joko',
      code: 'PTG-014',
      areas: [WorkArea('RT 04', 'Senin, Kamis')],
    ),
    stops: [
      for (final (index, MapEntry(key: id, value: (status, problem)))
          in status.entries.take(houseCount).indexed)
        PickupStop(
          id: id,
          address: 'Jl. Melati No. ${index + 1}',
          landmark: 'Pagar hijau',
          resident: 'Warga ${index + 1}',
          area: 'RT 04',
          point: LatLng(-6.2 - index * 0.001, 106.8 + index * 0.001),
          status: status,
          problem: problem,
        ),
    ],
    notices: [
      OfficerNotice(
        id: 'n',
        title: 'Pagar sudah dibuka',
        body: 'Jl. Melati No. 2 bisa diangkut.',
        when: '07.55',
        stopId: 'b',
        isRead: isNoticeRead,
      ),
    ],
  );

  void _set(String id, StopStatus value, [String? problem]) {
    if (isOffline) throw const AppFailure('Tidak ada internet.');
    status[id] = (value, problem);
  }

  @override
  Future<void> complete(String stopId, Uint8List jpeg) async =>
      _set(stopId, StopStatus.done);

  @override
  Future<void> reportProblem(String stopId, String problem) async =>
      _set(stopId, StopStatus.problem, problem);

  @override
  Future<void> reopen(String stopId) async => _set(stopId, StopStatus.pending);

  @override
  Future<void> markNoticesRead(List<String> ids) async => isNoticeRead = true;
}
