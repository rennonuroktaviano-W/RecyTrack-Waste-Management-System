import '../shared/models/officer_models.dart';
import 'officer_repository.dart';

class SampleOfficerRepository implements OfficerRepository {
  const SampleOfficerRepository();

  @override
  Officer loadOfficer() => const Officer(
    name: 'Pak Joko',
    id: 'PTG-014',
    areas: [
      WorkArea('RT 04', 'Senin, Kamis'),
      WorkArea('RT 06', 'Rabu, Sabtu'),
    ],
  );

  @override
  List<String> loadRoads() => const ['Jl. Melati', 'Jl. Kenanga', 'Jl. Mawar'];

  @override
  List<PickupStop> loadStops() {
    const done = StopStatus.done;
    const pending = StopStatus.pending;
    const rows = [
      ('Jl. Melati No. 3', 'Pak Hadi', 0.26, 0, true, done),
      ('Jl. Melati No. 5', 'Bu Rina', 0.43, 0, true, done),
      ('Jl. Melati No. 9', 'Pak Dedi', 0.67, 0, true, done),
      ('Jl. Melati No. 12', 'Bu Sari', 0.79, 0, false, done),
      ('Jl. Melati No. 6', 'Pak Yanto', 0.43, 0, false, StopStatus.problem),
      ('Jl. Melati No. 4', 'Bu Lina', 0.26, 0, false, done),
      ('Jl. Kenanga No. 8', 'Pak Agus', 0.67, 1, false, pending),
      ('Jl. Kenanga No. 11', 'Bu Wati', 0.79, 1, true, pending),
      ('Jl. Kenanga No. 6', 'Pak Rudi', 0.43, 1, false, pending),
      ('Jl. Kenanga No. 2', 'Bu Ani', 0.26, 1, false, pending),
      ('Jl. Mawar No. 4', 'Pak Eko', 0.32, 2, true, pending),
      ('Jl. Mawar No. 9', 'Bu Maya', 0.67, 2, true, pending),
    ];
    return [
      for (final (address, resident, x, road, above, status) in rows)
        PickupStop(
          address: address,
          resident: resident,
          x: x,
          road: road,
          isAboveRoad: above,
          status: status,
          problem: status == StopStatus.problem ? 'Pagar terkunci' : null,
        ),
    ];
  }

  @override
  List<OfficerNotice> loadNotices() => const [
    OfficerNotice(
      title: 'Pagar sudah dibuka',
      body: 'Jl. Melati No. 6 bisa diangkut sekarang.',
      when: '07.55',
      target: OfficerNoticeTarget.stop,
      stopIndex: 4,
    ),
    OfficerNotice(
      title: 'Rute hari ini siap',
      body: '12 rumah di RT 04.',
      when: '06.30',
      target: OfficerNoticeTarget.list,
      isRead: true,
    ),
    OfficerNotice(
      title: 'Jadwal berikutnya',
      body: 'RT 06, hari Rabu.',
      when: 'Kemarin',
      target: OfficerNoticeTarget.profile,
      isRead: true,
    ),
  ];
}
