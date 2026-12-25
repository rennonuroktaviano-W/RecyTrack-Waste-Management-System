import 'package:latlong2/latlong.dart';
import 'package:recytrack/core/app_failure.dart';
import 'package:recytrack/services/resident_repository.dart';
import 'package:recytrack/shared/models/resident_models.dart';

/// Meniru perilaku database untuk tes, dengan data di memori.
class FakeResidentRepository implements ResidentRepository {
  FakeResidentRepository({bool hasHome = true, this.bills = const [thisWeek]})
    : resident = hasHome ? _sari : null;

  static const thisWeek = (day: 21, status: BillStatus.due);
  static const _sari = Resident(
    name: 'Sari Wulandari',
    address: 'Jl. Melati No. 12',
    landmark: 'Pagar hijau',
    point: LatLng(-6.2, 106.8),
    isVerified: true,
  );
  static const schedule = PickupSchedule(
    weekdays: {DateTime.monday, DateTime.thursday},
    start: Duration(hours: 7),
    end: Duration(hours: 9),
    officer: 'Pak Joko',
  );

  Resident? resident;

  /// Tanggal Senin di bulan Desember 2026 dan status iurannya.
  List<({int day, BillStatus status})> bills;
  List<PickupRecord> history = [
    PickupRecord(time: DateTime(2026, 12, 24, 7, 42)),
    PickupRecord(
      time: DateTime(2026, 12, 21, 7, 30),
      problem: 'Pagar terkunci',
    ),
  ];
  List<ChatMessage> messages = const [
    ChatMessage(text: 'Ditaruh di depan pagar ya.', fromResident: false),
  ];
  Set<String> readNotices = {};
  Set<Reminder> muted = {};
  bool isOffline = false;
  int repickupRequests = 0;

  void _checkConnection() {
    if (isOffline) throw const AppFailure('Tidak ada internet.');
  }

  @override
  Future<ResidentData?> load() async {
    _checkConnection();
    final resident = this.resident;
    if (resident == null) return null;
    if (!resident.isVerified) return ResidentData(resident: resident);
    return ResidentData(
      resident: resident,
      area: 'RT 04',
      schedule: schedule,
      weeklyFee: 10000,
      bills: [
        for (final (:day, :status) in bills)
          Bill(
            weekStart: DateTime(2026, 12, day),
            amount: 10000,
            status: status,
          ),
      ],
      history: history,
      messages: messages,
      notices: [
        for (final (id, title, target) in const [
          ('1', 'Iuran belum dibayar', NoticeTarget.billing),
          ('2', 'Balasan dari admin', NoticeTarget.chat),
        ])
          Notice(
            id: id,
            title: title,
            body: 'Isi notifikasi',
            when: 'Kamis, 24 Des',
            target: target,
            isRead: readNotices.contains(id),
          ),
      ],
      mutedReminders: {...muted},
    );
  }

  @override
  Future<void> saveHome({
    required String name,
    required String address,
    required String landmark,
    required LatLng point,
  }) async {
    _checkConnection();
    resident = Resident(
      name: name,
      address: address,
      landmark: landmark,
      point: point,
      isVerified: false,
    );
  }

  @override
  Future<void> requestCashPayment(int weeks) async {
    _checkConnection();
    bills = [
      for (final bill in bills)
        (day: bill.day, status: BillStatus.waitingConfirmation),
    ];
  }

  @override
  Future<void> requestRepickup() async {
    _checkConnection();
    repickupRequests += 1;
  }

  @override
  Future<void> sendMessage(String text) async {
    _checkConnection();
    messages = [...messages, ChatMessage(text: text, fromResident: true)];
  }

  @override
  Future<void> markNoticesRead(List<String> ids) async =>
      readNotices = {...readNotices, ...ids};

  @override
  Future<void> setReminder(Reminder reminder, {required bool enabled}) async =>
      muted = enabled ? muted.difference({reminder}) : {...muted, reminder};
}
