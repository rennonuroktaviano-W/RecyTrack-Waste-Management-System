import 'package:flutter_test/flutter_test.dart';
import 'package:recytrack/core/app_failure.dart';
import 'package:recytrack/shared/models/resident_models.dart';
import 'package:recytrack/shared/resident_controller.dart';

import '../support/fake_resident_repository.dart';

Future<ResidentController> controllerAt(
  DateTime time, [
  FakeResidentRepository? repository,
]) async {
  final controller = ResidentController(
    repository: repository ?? FakeResidentRepository(),
    now: () => time,
  );
  await controller.start();
  return controller;
}

void main() {
  final friday = DateTime(2026, 12, 25, 10);

  test('menghitung pengangkutan berikutnya', () async {
    final controller = await controllerAt(friday);
    expect(controller.nextPickup, DateTime(2026, 12, 28));
    expect(controller.daysUntilPickup, 3);
  });

  test('hari angkut dihitung hari ini sampai jam selesai', () async {
    final before = await controllerAt(DateTime(2026, 12, 28, 6));
    final after = await controllerAt(DateTime(2026, 12, 28, 9));
    expect(before.daysUntilPickup, 0);
    expect(after.daysUntilPickup, 3);
  });

  test('rumah yang sudah ditangani hari ini menunggu jadwal berikut', () async {
    final controller = await controllerAt(DateTime(2026, 12, 24, 8));
    expect(controller.daysUntilPickup, 4);
  });

  test('tagihan terlama dihitung dulu, sisanya iuran biasa', () async {
    final controller = await controllerAt(
      friday,
      FakeResidentRepository(
        bills: const [
          (day: 14, status: BillStatus.due),
          FakeResidentRepository.thisWeek,
        ],
      ),
    );
    expect(controller.billStatus, BillStatus.due);
    expect(controller.dueAmount, 20000);
    expect(controller.priceFor(1), 10000);
    expect(controller.priceFor(4), 40000);
    expect(controller.dueBills.last.dueDate, DateTime(2026, 12, 27));
  });

  test('bayar tunai menunggu konfirmasi pengurus', () async {
    final controller = await controllerAt(friday);
    await controller.payCash();
    expect(controller.billStatus, BillStatus.waitingConfirmation);
    expect(controller.waitingAmount, 10000);
    expect(controller.canPay, isFalse);
  });

  test('iuran lunas berlaku sampai hari Minggu', () async {
    final controller = await controllerAt(
      friday,
      FakeResidentRepository(bills: const [(day: 21, status: BillStatus.paid)]),
    );
    expect(controller.billStatus, BillStatus.paid);
    expect(controller.paidUntil, DateTime(2026, 12, 27));
  });

  test('membuka notifikasi menandai dibaca dan pindah tab', () async {
    final controller = await controllerAt(friday);
    expect(controller.unreadCount, 2);
    await controller.openNotice(controller.data.notices.first);
    expect(controller.unreadCount, 1);
    expect(controller.tab, HomeTab.billing);
  });

  test('gagal menyimpan tidak mengunci tombol', () async {
    final repository = FakeResidentRepository();
    final controller = await controllerAt(friday, repository);
    repository.isOffline = true;
    await expectLater(controller.payCash(), throwsA(isA<AppFailure>()));
    expect(controller.isBusy, isFalse);
    expect(controller.billStatus, BillStatus.due);
  });
}
