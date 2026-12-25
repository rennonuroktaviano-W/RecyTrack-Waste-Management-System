import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recytrack/app/app.dart';
import 'package:recytrack/app/theme.dart';
import 'package:recytrack/features/officer/officer_controller.dart';
import 'package:recytrack/services/sample_officer_repository.dart';
import 'package:recytrack/services/auth_service.dart';
import 'package:recytrack/shared/models/officer_models.dart';
import 'package:recytrack/shared/resident_controller.dart';

import '../support/fake_auth_service.dart';
import '../support/fake_resident_repository.dart';

void main() {
  DateTime now() => DateTime(2026, 12, 28, 8);
  OfficerController newController() =>
      OfficerController(repository: const SampleOfficerRepository(), now: now);

  test('menyelesaikan semua rumah mengakhiri rute', () {
    final controller = newController();
    expect(controller.handledCount, 6);
    controller.reportProblem('Jalan tertutup');
    expect(controller.stops[6].problem, 'Jalan tertutup');
    while (controller.step != OfficerStep.finished) {
      controller.completeSelected();
    }
    expect(controller.handledCount, 12);
  });

  test('rumah bermasalah bisa diangkut ulang', () {
    final controller = newController()
      ..select(4)
      ..reopenSelected();
    expect(controller.handledCount, 5);
    controller.completeSelected();
    expect(controller.stops[4].status, StopStatus.done);
    expect(controller.stops[4].problem, isNull);
    expect(controller.selectedIndex, 6);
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
        officer: newController(),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Masuk sebagai petugas'));
    await tester.enterText(find.byKey(const Key('phone')), '081200000000');
    await tap(tester, find.text('Kirim kode'));
    await tap(tester, find.text('Mulai kerja'));
    expect(find.text('Kode harus 6 angka.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tap(tester, find.text('Mulai kerja'));
  }

  testWidgets('angkut dengan foto lalu lapor masalah', (tester) async {
    await signIn(tester);
    expect(find.text('6 dari 12 rumah'), findsOneWidget);
    expect(find.text('Jl. Kenanga No. 8'), findsOneWidget);

    await tap(tester, find.text('Sudah diangkut'));
    await tap(tester, find.text('Ambil dan kirim'));
    expect(find.text('7 dari 12 rumah'), findsOneWidget);
    expect(find.text('Jl. Kenanga No. 11'), findsOneWidget);

    await tap(tester, find.text('Ada masalah'));
    await tap(tester, find.text('Pagar terkunci'));
    expect(find.text('8 dari 12 rumah'), findsOneWidget);

    await tap(tester, find.byKey(const Key('pin-0')));
    expect(find.text('Jl. Melati No. 3'), findsOneWidget);
    expect(find.text('Ke rumah berikutnya'), findsOneWidget);
  });

  testWidgets('notifikasi membuka rumah bermasalah', (tester) async {
    await signIn(tester);
    await tap(tester, find.byTooltip('Notifikasi, 1 belum dibaca'));
    await tap(tester, find.text('Pagar sudah dibuka'));
    expect(find.text('Angkut sekarang'), findsOneWidget);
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
