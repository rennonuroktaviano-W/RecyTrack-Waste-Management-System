import 'package:flutter/foundation.dart';

import '../services/resident_repository.dart';
import 'models/resident_models.dart';

enum HomeTab { home, billing, history, chat }

enum Reminder {
  pickup('Malam sebelum pengangkutan'),
  billing('Iuran jatuh tempo'),
  done('Sampah selesai diangkut');

  const Reminder(this.label);

  final String label;
}

/// Seluruh state aplikasi Warga, terpisah dari tampilan.
class ResidentController extends ChangeNotifier {
  ResidentController({required this.repository, required this.now}) {
    _load();
  }

  final ResidentRepository repository;
  final DateTime Function() now;

  static const planOptions = [1, 4, 12];
  static const reportDraft = 'Halo Admin, sampah di rumah saya belum diangkut.';

  late Resident resident;
  late PickupSchedule schedule;
  late List<PickupRecord> history;
  late List<ChatMessage> messages;
  late List<Notice> notices;

  late HomeTab tab;
  late bool pinSaved;
  late int planWeeks;
  late PaymentMethod method;
  late BillStatus billStatus;
  late String chatDraft;
  late Set<Reminder> reminders;

  void _load() {
    resident = repository.loadResident();
    schedule = repository.loadSchedule();
    history = repository.loadHistory();
    messages = repository.loadMessages();
    notices = repository.loadNotices();
    tab = HomeTab.home;
    pinSaved = false;
    planWeeks = 1;
    method = PaymentMethod.qris;
    billStatus = BillStatus.due;
    chatDraft = '';
    reminders = Reminder.values.toSet();
  }

  DateTime get today {
    final time = now();
    return DateTime(time.year, time.month, time.day);
  }

  DateTime get nextPickup => schedule.nextPickup(now());

  int get daysUntilPickup => DateTime.utc(
    nextPickup.year,
    nextPickup.month,
    nextPickup.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  List<DateTime> get upcomingWeek => [
    for (var i = 0; i < 7; i++)
      DateTime(today.year, today.month, today.day + i),
  ];

  /// Iuran jatuh tempo setiap hari Minggu.
  DateTime get dueDate =>
      DateTime(today.year, today.month, today.day + 7 - today.weekday);

  DateTime get paidUntil =>
      DateTime(dueDate.year, dueDate.month, dueDate.day + 7 * planWeeks);

  int priceFor(int weeks) => repository.weeklyFee * weeks;

  int get total => priceFor(planWeeks);

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  void openTab(HomeTab value) {
    tab = value;
    notifyListeners();
  }

  void selectPlan(int weeks) {
    planWeeks = weeks;
    notifyListeners();
  }

  void selectMethod(PaymentMethod value) {
    method = value;
    notifyListeners();
  }

  void pay() {
    if (billStatus != BillStatus.due) return;
    billStatus = method == PaymentMethod.cash
        ? BillStatus.waitingConfirmation
        : BillStatus.paid;
    notifyListeners();
  }

  void saveHome({
    required String name,
    required String address,
    required String landmark,
    required HomePin pin,
  }) {
    final trimmed = name.trim();
    resident = Resident(
      name: trimmed,
      greeting: trimmed == resident.name
          ? resident.greeting
          : trimmed.split(' ').first,
      address: address.trim(),
      landmark: landmark.trim(),
      pin: pin,
    );
    pinSaved = true;
    tab = HomeTab.home;
    notifyListeners();
  }

  void reportMissedPickup() {
    chatDraft = reportDraft;
    openTab(HomeTab.chat);
  }

  void sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    messages = [...messages, ChatMessage(text: trimmed, fromResident: true)];
    chatDraft = '';
    notifyListeners();
  }

  void openNotice(Notice notice) {
    notices = [
      for (final item in notices)
        identical(item, notice) ? item.markRead() : item,
    ];
    openTab(switch (notice.target) {
      NoticeTarget.home => HomeTab.home,
      NoticeTarget.billing => HomeTab.billing,
      NoticeTarget.chat => HomeTab.chat,
      NoticeTarget.history => HomeTab.history,
    });
  }

  void markAllRead() {
    notices = [for (final notice in notices) notice.markRead()];
    notifyListeners();
  }

  void toggleReminder(Reminder reminder) {
    reminders = reminders.contains(reminder)
        ? reminders.difference({reminder})
        : {...reminders, reminder};
    notifyListeners();
  }

  /// Keluar mengembalikan data contoh ke keadaan awal.
  void signOut() {
    _load();
    notifyListeners();
  }
}
