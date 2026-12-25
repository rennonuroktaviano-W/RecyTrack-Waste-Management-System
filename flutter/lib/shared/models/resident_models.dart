/// Titik rumah pada peta, dalam pecahan 0 sampai 1 dari lebar dan tinggi peta.
class HomePin {
  const HomePin(this.x, this.y);

  final double x;
  final double y;
}

class Resident {
  const Resident({
    required this.name,
    required this.greeting,
    required this.address,
    required this.landmark,
    required this.pin,
  });

  final String name;
  final String greeting;
  final String address;
  final String landmark;
  final HomePin pin;
}

class PickupSchedule {
  const PickupSchedule({
    required this.weekdays,
    required this.startHour,
    required this.endHour,
    required this.officer,
  });

  /// Memakai konstanta [DateTime.monday] sampai [DateTime.sunday].
  final Set<int> weekdays;
  final int startHour;
  final int endHour;
  final String officer;

  bool isPickupDay(DateTime date) => weekdays.contains(date.weekday);

  /// Tanggal pengangkutan berikutnya. Hari ini dihitung selama belum lewat.
  DateTime nextPickup(DateTime now) {
    var date = DateTime(now.year, now.month, now.day);
    if (now.hour >= endHour) date = _addDays(date, 1);
    while (!isPickupDay(date)) {
      date = _addDays(date, 1);
    }
    return date;
  }

  /// Beberapa tanggal pengangkutan terakhir sebelum hari ini, terbaru dulu.
  List<DateTime> previousPickups(DateTime now, int count) {
    final result = <DateTime>[];
    var date = DateTime(now.year, now.month, now.day);
    while (result.length < count) {
      date = _addDays(date, -1);
      if (isPickupDay(date)) result.add(date);
    }
    return result;
  }

  static DateTime _addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);
}

enum PaymentMethod {
  qris('QRIS', 'Semua e-wallet dan mobile banking'),
  transfer('Transfer bank', 'Lewat nomor virtual account'),
  cash('Tunai', 'Bayar langsung ke pengurus RT');

  const PaymentMethod(this.label, this.description);

  final String label;
  final String description;
}

enum BillStatus { due, waitingConfirmation, paid }

class PickupRecord {
  const PickupRecord({required this.time, this.problem});

  final DateTime time;

  /// Alasan jika sampah tidak terangkut.
  final String? problem;

  bool get isDone => problem == null;
}

class ChatMessage {
  const ChatMessage({required this.text, required this.fromResident});

  final String text;
  final bool fromResident;
}

enum NoticeTarget { home, billing, chat, history }

class Notice {
  const Notice({
    required this.title,
    required this.body,
    required this.when,
    required this.target,
    this.isRead = false,
  });

  final String title;
  final String body;
  final String when;
  final NoticeTarget target;
  final bool isRead;

  Notice markRead() => Notice(
    title: title,
    body: body,
    when: when,
    target: target,
    isRead: true,
  );
}
