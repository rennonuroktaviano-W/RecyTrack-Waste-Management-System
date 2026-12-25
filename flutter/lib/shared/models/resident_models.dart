import 'package:latlong2/latlong.dart';

class Resident {
  const Resident({
    required this.name,
    required this.address,
    required this.landmark,
    required this.point,
    required this.isVerified,
  });

  final String name;
  final String address;
  final String landmark;
  final LatLng point;
  final bool isVerified;

  String get firstName => name.split(' ').first;
}

class PickupSchedule {
  const PickupSchedule({
    required this.weekdays,
    required this.start,
    required this.end,
    required this.officer,
  });

  /// Tidak boleh kosong. Memakai konstanta [DateTime.monday] sampai
  /// [DateTime.sunday].
  final Set<int> weekdays;

  /// Jam mulai dan selesai, dihitung dari tengah malam.
  final Duration start;
  final Duration end;
  final String officer;

  bool isPickupDay(DateTime date) => weekdays.contains(date.weekday);

  /// Tanggal pengangkutan berikutnya. Hari ini dihitung selama belum lewat
  /// jamnya dan rumah belum ditangani.
  DateTime nextPickup(DateTime now, {bool isTodayHandled = false}) {
    var date = DateTime(now.year, now.month, now.day);
    if (isTodayHandled || !now.isBefore(date.add(end))) {
      date = _nextDay(date);
    }
    while (!isPickupDay(date)) {
      date = _nextDay(date);
    }
    return date;
  }

  static DateTime _nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);
}

/// [none]: belum ada tagihan sama sekali.
enum BillStatus { none, due, waitingConfirmation, paid }

class Bill {
  const Bill({
    required this.weekStart,
    required this.amount,
    required this.status,
  });

  /// Selalu hari Senin.
  final DateTime weekStart;
  final int amount;
  final BillStatus status;

  /// Hari Minggu di pekan yang sama.
  DateTime get dueDate =>
      DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
}

class PickupRecord {
  const PickupRecord({required this.time, this.problem, this.photoUrl});

  final DateTime time;

  /// Alasan jika sampah tidak terangkut.
  final String? problem;

  /// Alamat sementara foto bukti, hanya untuk pengangkutan terbaru.
  final String? photoUrl;

  bool get isDone => problem == null;
}

class ChatMessage {
  const ChatMessage({required this.text, required this.fromResident});

  final String text;
  final bool fromResident;
}

enum NoticeTarget { billing, chat, history }

class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    required this.target,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String when;
  final NoticeTarget target;
  final bool isRead;
}

/// Notifikasi yang bisa dimatikan. [name] sama dengan jenisnya di database.
enum Reminder {
  done('Sampah selesai diangkut'),
  message('Balasan dari admin');

  const Reminder(this.label);

  final String label;
}

/// Semua data yang dibutuhkan layar Warga.
class ResidentData {
  const ResidentData({
    required this.resident,
    this.area,
    this.schedule,
    this.weeklyFee,
    this.bills = const [],
    this.history = const [],
    this.messages = const [],
    this.notices = const [],
    this.mutedReminders = const {},
  });

  final Resident resident;
  final String? area;

  /// Null sampai rumah punya wilayah dan jadwalnya diisi admin.
  final PickupSchedule? schedule;
  final int? weeklyFee;

  /// Terlama lebih dulu.
  final List<Bill> bills;

  /// Terbaru lebih dulu.
  final List<PickupRecord> history;
  final List<ChatMessage> messages;
  final List<Notice> notices;
  final Set<Reminder> mutedReminders;
}
