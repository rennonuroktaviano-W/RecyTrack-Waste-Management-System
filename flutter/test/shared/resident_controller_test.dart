import 'package:flutter_test/flutter_test.dart';
import 'package:recytrack/services/sample_resident_repository.dart';
import 'package:recytrack/shared/models/resident_models.dart';
import 'package:recytrack/shared/resident_controller.dart';

ResidentController controllerAt(DateTime time) => ResidentController(
  repository: SampleResidentRepository(now: () => time),
  now: () => time,
);

void main() {
  final friday = DateTime(2026, 12, 25, 10);

  test('menghitung pengangkutan berikutnya', () {
    final controller = controllerAt(friday);
    expect(controller.nextPickup, DateTime(2026, 12, 28));
    expect(controller.daysUntilPickup, 3);
  });

  test('hari angkut dihitung hari ini sampai jam selesai', () {
    expect(controllerAt(DateTime(2026, 12, 28, 6)).daysUntilPickup, 0);
    expect(controllerAt(DateTime(2026, 12, 28, 9)).daysUntilPickup, 3);
  });

  test('riwayat hanya berisi hari angkut sebelum hari ini', () {
    final dates = controllerAt(friday).history.map((r) => r.time.day);
    expect(dates, [24, 21, 17, 14, 10]);
  });

  test('jatuh tempo hari Minggu, juga saat hari ini Minggu', () {
    expect(controllerAt(friday).dueDate, DateTime(2026, 12, 27));
    expect(
      controllerAt(DateTime(2026, 12, 27, 8)).dueDate,
      DateTime(2026, 12, 27),
    );
  });

  test('bayar non-tunai langsung lunas', () {
    final controller = controllerAt(friday)
      ..selectPlan(4)
      ..pay();
    expect(controller.total, 40000);
    expect(controller.billStatus, BillStatus.paid);
    expect(controller.paidUntil, DateTime(2027, 1, 24));
  });

  test('bayar tunai menunggu konfirmasi', () {
    final controller = controllerAt(friday)
      ..selectMethod(PaymentMethod.cash)
      ..pay();
    expect(controller.billStatus, BillStatus.waitingConfirmation);
  });

  test('membuka notifikasi menandai dibaca dan pindah tab', () {
    final controller = controllerAt(friday);
    expect(controller.unreadCount, 2);
    controller.openNotice(controller.notices[1]);
    expect(controller.unreadCount, 1);
    expect(controller.tab, HomeTab.billing);
  });

  test('pesan kosong tidak terkirim', () {
    final controller = controllerAt(friday);
    final count = controller.messages.length;
    controller.sendMessage('   ');
    expect(controller.messages.length, count);
  });

  test('keluar mengembalikan data contoh', () {
    final controller = controllerAt(friday)
      ..pay()
      ..signOut();
    expect(controller.billStatus, BillStatus.due);
  });
}
