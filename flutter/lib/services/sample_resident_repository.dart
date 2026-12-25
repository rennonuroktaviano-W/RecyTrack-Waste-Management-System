import '../core/formatters.dart';
import '../shared/models/resident_models.dart';
import 'resident_repository.dart';

/// Data contoh. Tanggal mengikuti jam perangkat agar jadwal tetap masuk akal.
class SampleResidentRepository implements ResidentRepository {
  SampleResidentRepository({required this.now});

  final DateTime Function() now;

  static const _schedule = PickupSchedule(
    weekdays: {DateTime.monday, DateTime.thursday},
    startHour: 7,
    endHour: 9,
    officer: 'Pak Joko',
  );

  @override
  int get weeklyFee => 10000;

  @override
  Resident loadResident() => const Resident(
    name: 'Sari Wulandari',
    greeting: 'Bu Sari',
    address: 'Jl. Melati No. 12, RT 04',
    landmark: 'Pagar hijau, sebelah warung',
    pin: HomePin(0.51, 0.56),
  );

  @override
  PickupSchedule loadSchedule() => _schedule;

  @override
  List<PickupRecord> loadHistory() {
    const details = [
      (42, null),
      (65, null),
      (30, 'Pagar terkunci'),
      (50, null),
      (38, null),
    ];
    final dates = _schedule.previousPickups(now(), details.length);
    return [
      for (final (index, (minutes, problem)) in details.indexed)
        PickupRecord(
          time: dates[index].add(
            Duration(hours: _schedule.startHour, minutes: minutes),
          ),
          problem: problem,
        ),
    ];
  }

  @override
  List<ChatMessage> loadMessages() => const [
    ChatMessage(
      text: 'Pak, kalau sampahnya lebih dari dua kantong bisa diangkut?',
      fromResident: true,
    ),
    ChatMessage(
      text: 'Bisa, Bu. Ditaruh jadi satu di depan pagar ya.',
      fromResident: false,
    ),
    ChatMessage(text: 'Siap, terima kasih.', fromResident: true),
  ];

  @override
  List<Notice> loadNotices() {
    final next = _schedule.nextPickup(now());
    final last = _schedule.previousPickups(now(), 1).first;
    return [
      Notice(
        title: '${dayName(next)} sampah diangkut',
        body: 'Taruh di depan pagar sebelum 07.00.',
        when: 'Hari ini',
        target: NoticeTarget.home,
      ),
      Notice(
        title: 'Iuran belum dibayar',
        body: '${formatRupiah(weeklyFee)} untuk minggu ini.',
        when: 'Hari ini',
        target: NoticeTarget.billing,
      ),
      const Notice(
        title: 'Balasan dari admin',
        body: 'Bisa, Bu. Ditaruh jadi satu ya.',
        when: 'Kemarin',
        target: NoticeTarget.chat,
        isRead: true,
      ),
      Notice(
        title: 'Sampah sudah diangkut',
        body: '${_schedule.officer} mengirim foto bukti.',
        when: formatDayDate(last),
        target: NoticeTarget.history,
        isRead: true,
      ),
    ];
  }
}
