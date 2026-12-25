import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recytrack/app/app.dart';
import 'package:recytrack/app/theme.dart';
import 'package:recytrack/features/officer/officer_controller.dart';
import 'package:recytrack/services/sample_officer_repository.dart';
import 'package:recytrack/services/sample_resident_repository.dart';
import 'package:recytrack/shared/resident_controller.dart';

void main() {
  DateTime now() => DateTime(2026, 12, 25, 10);

  Future<void> start(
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
        controller: ResidentController(
          repository: SampleResidentRepository(now: now),
          now: now,
        ),
        officer: OfficerController(
          repository: const SampleOfficerRepository(),
          now: now,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('phone')), '081200000000');
    await tap(tester, find.text('Kirim kode'));
    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tap(tester, find.widgetWithText(FilledButton, 'Masuk'));
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  testWidgets('nomor salah menampilkan pesan', (tester) async {
    await start(tester);
    await tester.enterText(find.byKey(const Key('phone')), '123');
    await tap(tester, find.text('Kirim kode'));
    expect(find.textContaining('diawali 08'), findsOneWidget);
  });

  testWidgets('masuk lalu bayar iuran sampai lunas', (tester) async {
    await start(tester);
    await signIn(tester);
    expect(find.text('3 hari\nlagi'), findsOneWidget);

    await tap(tester, find.widgetWithText(FilledButton, 'Bayar iuran'));
    await tap(tester, find.text('4 minggu'));
    await tap(tester, find.text('Bayar Rp40.000'));
    expect(find.text('Iuran sudah lunas'), findsOneWidget);

    await tap(tester, find.text('Kembali ke beranda'));
    expect(find.text('Lunas sampai 24 Jan.'), findsOneWidget);
  });

  testWidgets('daftar wajib isi nama dan alamat', (tester) async {
    await start(tester);
    await tap(tester, find.text('Belum punya akun? Daftar'));
    await tap(tester, find.text('Simpan titik rumah'));
    expect(find.text('Nama belum diisi.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('name')), 'Dewi Lestari');
    await tester.enterText(find.byKey(const Key('address')), 'Jl. Mawar 1');
    await tap(tester, find.text('Simpan titik rumah'));
    expect(find.text('Halo, Dewi'), findsOneWidget);
    expect(find.textContaining('Titik rumah tersimpan'), findsOneWidget);
  });

  testWidgets('lapor mengisi pesan lalu mengirimnya', (tester) async {
    await start(tester);
    await signIn(tester);
    await tap(tester, find.text('Sampah saya belum diangkut'));
    final field = tester.widget<TextField>(find.byKey(const Key('message')));
    expect(field.controller!.text, ResidentController.reportDraft);

    await tap(tester, find.byTooltip('Kirim'));
    expect(find.text(ResidentController.reportDraft), findsOneWidget);
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('notifikasi, profil, dan keluar', (tester) async {
    await start(tester);
    await signIn(tester);
    await tap(tester, find.byTooltip('Notifikasi, 2 belum dibaca'));
    await tap(tester, find.text('Iuran belum dibayar'));
    expect(find.text('Untuk berapa lama?'), findsOneWidget);

    await tap(tester, tab('Beranda'));
    await tap(tester, find.byTooltip('Profil'));
    await tap(tester, find.text('Iuran jatuh tempo'));
    final tile = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Iuran jatuh tempo'),
    );
    expect(tile.value, isFalse);

    await tap(tester, find.text('Keluar'));
    expect(find.text('Kirim kode'), findsOneWidget);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 740), 1.6),
  ]) {
    testWidgets('tidak ada tampilan terpotong di $size, teks x$scale', (
      tester,
    ) async {
      await start(tester, size: size, textScale: scale);
      await signIn(tester);
      for (final label in ['Iuran', 'Riwayat', 'Pesan', 'Beranda']) {
        await tap(tester, tab(label));
      }
      await tap(tester, find.byTooltip('Notifikasi, 2 belum dibaca'));
      await tap(tester, find.byTooltip('Kembali'));
      await tap(tester, find.byTooltip('Profil'));
      await tap(tester, find.text('Titik rumah'));
      expect(find.text('Di mana rumah kamu?'), findsOneWidget);
    });
  }
}
