import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recytrack/app/app.dart';
import 'package:recytrack/app/theme.dart';
import 'package:recytrack/core/app_failure.dart';
import 'package:recytrack/features/officer/officer_controller.dart';
import 'package:recytrack/services/auth_service.dart';
import 'package:recytrack/shared/models/officer_models.dart';
import 'package:recytrack/shared/resident_controller.dart';
import 'package:recytrack/shared/widgets/street_map.dart';

import '../support/fake_auth_service.dart';
import '../support/fake_officer_repository.dart';
import '../support/fake_resident_repository.dart';

void main() {
  DateTime now() => DateTime(2026, 12, 28, 8);

  setUpAll(() => StreetMap.loadTiles = false);

  OfficerController newController({
    FakeOfficerRepository? repository,
    bool cancelPhoto = false,
  }) => OfficerController(
    repository: repository ?? FakeOfficerRepository(),
    takePhoto: () async => cancelPhoto ? null : Uint8List(1),
    now: now,
  );

  test('menyelesaikan semua rumah mengakhiri rute', () async {
    final controller = newController();
    await controller.start();
    expect(controller.handledCount, 2);
    expect(controller.selected!.id, 'c');
    await controller.reportProblem('Jalan tertutup');
    expect(controller.stops[2].problem, 'Jalan tertutup');
    await controller.completeSelected();
    expect(controller.step, OfficerStep.finished);
    expect(controller.handledCount, 4);
  });

  test('rumah bermasalah bisa diangkut ulang', () async {
    final controller = newController();
    await controller.start();
    controller.select(controller.stops[1]);
    await controller.reopenSelected();
    expect(controller.handledCount, 1);
    await controller.completeSelected();
    expect(controller.stops[1].status, StopStatus.done);
    expect(controller.selected!.id, 'c');
  });

  test('batal memotret tidak mengubah status', () async {
    final controller = newController(cancelPhoto: true);
    await controller.start();
    await controller.completeSelected();
    expect(controller.handledCount, 2);
  });

  test('gagal mengirim tetap di rumah yang sama', () async {
    final repository = FakeOfficerRepository();
    final controller = newController(repository: repository);
    await controller.start();
    repository.isOffline = true;
    await expectLater(
      controller.completeSelected(),
      throwsA(isA<AppFailure>()),
    );
    expect(controller.selected!.id, 'c');
    expect(controller.isBusy, isFalse);
  });

  test('memuat ulang tidak memindahkan rumah yang dibuka', () async {
    final controller = newController();
    await controller.start();
    controller.select(controller.stops[3]);
    controller.openStep(OfficerStep.photo);
    await controller.refresh();
    expect(controller.selected!.id, 'd');
    expect(controller.step, OfficerStep.photo);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> signIn(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    FakeOfficerRepository? repository,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      RecyTrackApp(
        theme: AppTheme.offline(),
        auth: FakeAuthService(role: UserRole.officer),
        controller: ResidentController(
          repository: FakeResidentRepository(),
          now: now,
        ),
        officer: newController(repository: repository),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Masuk sebagai petugas'));
    await tester.enterText(find.byKey(const Key('phone')), '081200000000');
    await tap(tester, find.text('Kirim kode'));
    await tap(tester, find.text('Mulai kerja'));
    expect(find.text('Kode harus 6 angka.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('code')),
      FakeAuthService.validCode,
    );
    await tap(tester, find.text('Mulai kerja'));
  }

  testWidgets('angkut dengan foto lalu lapor masalah', (tester) async {
    await signIn(tester);
    expect(find.text('2 dari 4 rumah'), findsOneWidget);
    expect(find.text('Jl. Melati No. 3'), findsOneWidget);
    expect(find.text('Petunjuk jalan'), findsOneWidget);

    await tap(tester, find.text('Sudah diangkut'));
    await tap(tester, find.text('Ambil dan kirim'));
    expect(find.text('3 dari 4 rumah'), findsOneWidget);
    expect(find.text('Jl. Melati No. 4'), findsOneWidget);

    await tap(tester, find.text('Ada masalah'));
    await tap(tester, find.text('Pagar terkunci'));
    expect(find.text('Rute hari ini selesai'), findsOneWidget);

    await tap(tester, find.byKey(const Key('pin-a')));
    expect(find.text('Jl. Melati No. 1'), findsOneWidget);
  });

  testWidgets('hari tanpa rute menampilkan keterangan', (tester) async {
    await signIn(tester, repository: FakeOfficerRepository(houseCount: 0));
    expect(find.text('Tidak ada rute hari ini'), findsOneWidget);
  });

  testWidgets('notifikasi membuka rumah bermasalah', (tester) async {
    await signIn(tester);
    await tap(tester, find.byTooltip('Notifikasi, 1 belum dibaca'));
    await tap(tester, find.text('Pagar sudah dibuka'));
    expect(find.text('Angkut sekarang'), findsOneWidget);
    expect(find.byTooltip('Notifikasi, 0 belum dibaca'), findsOneWidget);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 740), 1.6),
  ]) {
    testWidgets('petugas: tidak terpotong di $size, teks x$scale', (
      tester,
    ) async {
      await signIn(tester, size: size, textScale: scale);
      await tap(tester, find.text('Sudah diangkut'));
      await tap(tester, find.text('Batal'));
      await tap(tester, find.text('Ada masalah'));
      await tap(tester, find.text('Batal'));
      await tap(tester, find.byTooltip('Lihat daftar'));
      await tap(tester, find.byTooltip('Notifikasi, 1 belum dibaca'));
      await tap(tester, find.byTooltip('Kembali'));
      await tap(tester, find.byTooltip('Profil'));
      await tap(tester, find.text('Keluar'));
      expect(find.text('Kirim kode'), findsOneWidget);
    });
  }
}
