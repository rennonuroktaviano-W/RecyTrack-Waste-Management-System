import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../services/resident_repository.dart';
import 'models/resident_models.dart';

enum HomeTab { home, billing, history, chat }

/// Seluruh state aplikasi Warga, terpisah dari tampilan.
class ResidentController extends ChangeNotifier {
  ResidentController({required this.repository, required this.now});

  final ResidentRepository repository;
  final DateTime Function() now;

  static const planOptions = [1, 4, 12];
  static const reportDraft = 'Halo Admin, sampah di rumah saya belum diangkut.';

  ResidentData? _data;
  HomeTab tab = HomeTab.home;
  int planWeeks = 1;
  String chatDraft = '';
  bool isBusy = false;

  bool get hasHome => _data != null;

  /// Hanya boleh dibaca setelah [hasHome] bernilai true.
  ResidentData get data => _data!;

  Resident get resident => data.resident;
  PickupSchedule? get schedule => data.schedule;

  /// Memulai sesi baru setelah masuk.
  Future<void> start() async {
    _data = await repository.load();
    tab = HomeTab.home;
    planWeeks = 1;
    chatDraft = '';
    notifyListeners();
  }

  Future<void> refresh() async {
    _data = await repository.load() ?? _data;
    notifyListeners();
  }

  /// Menjalankan perubahan, lalu memuat ulang datanya. Ketukan kedua diabaikan
  /// selama yang pertama belum selesai.
  Future<void> _change(Future<void> Function() action) async {
    if (isBusy) return;
    isBusy = true;
    notifyListeners();
    try {
      await action();
      _data = await repository.load();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  DateTime get today {
    final time = now();
    return DateTime(time.year, time.month, time.day);
  }

  PickupRecord? get _todayRecord {
    final last = data.history.firstOrNull;
    if (last == null) return null;
    final time = last.time;
    return DateTime(time.year, time.month, time.day) == today ? last : null;
  }

  /// Alasan sampah hari ini belum terangkut. Null jika tidak ada masalah.
  String? get todayProblem => _todayRecord?.problem;

  DateTime? get nextPickup =>
      schedule?.nextPickup(now(), isTodayHandled: _todayRecord != null);

  int? get daysUntilPickup {
    final next = nextPickup;
    if (next == null) return null;
    return DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  }

  List<DateTime> get upcomingWeek => [
    for (var i = 0; i < 7; i++)
      DateTime(today.year, today.month, today.day + i),
  ];

  List<Bill> _billsWith(BillStatus status) => [
    for (final bill in data.bills)
      if (bill.status == status) bill,
  ];

  List<Bill> get dueBills => _billsWith(BillStatus.due);

  static int _sum(Iterable<Bill> bills) =>
      bills.fold(0, (total, bill) => total + bill.amount);

  int get dueAmount => _sum(dueBills);
  int get waitingAmount => _sum(_billsWith(BillStatus.waitingConfirmation));

  BillStatus get billStatus {
    if (waitingAmount > 0) return BillStatus.waitingConfirmation;
    if (dueBills.isNotEmpty) return BillStatus.due;
    return data.bills.isEmpty ? BillStatus.none : BillStatus.paid;
  }

  bool get canPay =>
      resident.isVerified &&
      data.weeklyFee != null &&
      billStatus != BillStatus.waitingConfirmation;

  DateTime get paidUntil => _billsWith(BillStatus.paid).last.dueDate;

  /// Sama seperti di database: tagihan terlama dulu, sisanya minggu berikutnya.
  int priceFor(int weeks) {
    final due = dueBills.take(weeks);
    return _sum(due) + (weeks - due.length) * data.weeklyFee!;
  }

  int get total => priceFor(planWeeks);

  int get unreadCount => data.notices.where((notice) => !notice.isRead).length;

  void openTab(HomeTab value) {
    tab = value;
    notifyListeners();
  }

  void selectPlan(int weeks) {
    planWeeks = weeks;
    notifyListeners();
  }

  Future<void> payCash() =>
      _change(() => repository.requestCashPayment(planWeeks));

  Future<void> saveHome({
    required String name,
    required String address,
    required String landmark,
    required LatLng point,
  }) async {
    await _change(
      () => repository.saveHome(
        name: name.trim(),
        address: address.trim(),
        landmark: landmark.trim(),
        point: point,
      ),
    );
    openTab(HomeTab.home);
  }

  void reportMissedPickup() {
    chatDraft = reportDraft;
    openTab(HomeTab.chat);
  }

  Future<void> requestRepickup() => _change(repository.requestRepickup);

  Future<void> sendMessage(String text) =>
      _change(() => repository.sendMessage(text.trim()));

  Future<void> openNotice(Notice notice) async {
    openTab(switch (notice.target) {
      NoticeTarget.billing => HomeTab.billing,
      NoticeTarget.chat => HomeTab.chat,
      NoticeTarget.history => HomeTab.history,
    });
    if (notice.isRead) return;
    await _change(() => repository.markNoticesRead([notice.id]));
  }

  Future<void> markAllRead() => _change(
    () => repository.markNoticesRead([
      for (final notice in data.notices)
        if (!notice.isRead) notice.id,
    ]),
  );

  bool isReminderOn(Reminder reminder) =>
      !data.mutedReminders.contains(reminder);

  Future<void> setReminder(Reminder reminder, {required bool enabled}) =>
      _change(() => repository.setReminder(reminder, enabled: enabled));
}
