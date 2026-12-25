import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recytrack/app/app.dart';
import 'package:recytrack/app/theme.dart';
import 'package:recytrack/features/officer/officer_controller.dart';
import 'package:recytrack/shared/models/resident_models.dart';
import 'package:recytrack/shared/resident_controller.dart';
import 'package:recytrack/shared/widgets/street_map.dart';

import '../support/fake_auth_service.dart';
import '../support/fake_officer_repository.dart';
import '../support/fake_resident_repository.dart';

void main() {
  DateTime now() => DateTime(2026, 12, 25, 10);

  setUpAll(() => StreetMap.loadTiles = false);

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    FakeAuthService? auth,
    FakeResidentRepository? repository,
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
        auth: auth ?? FakeAuthService(),
        controller: ResidentController(
          repository: repository ?? FakeResidentRepository(),
          now: now,
        ),
        officer: OfficerController(
          repository: FakeOfficerRepository(),
          takePhoto: () async => null,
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

  Future<void> signIn(
    WidgetTester tester, {
    String code = FakeAuthService.validCode,
  }) async {
    await tester.enterText(find.byKey(const Key('phone')), '081200000000');
    await tap(tester, find.text('Kirim kode'));
    await tester.enterText(find.byKey(const Key('code')), code);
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

  testWidgets('kode salah menampilkan pesan dan tetap di layar', (
    tester,
  ) async {
    await start(tester);
    await signIn(tester, code: '000000');
    expect(find.text('Kode salah.'), findsOneWidget);
    expect(find.text('Masukkan kode'), findsOneWidget);
  });

  testWidgets('masuk lalu bayar tunai', (tester) async {
    await start(tester);
    await signIn(tester);
    expect(find.text('Halo, Sari'), findsOneWidget);
    expect(find.text('3 hari\nlagi'), findsOneWidget);

    await tap(tester, find.widgetWithText(FilledButton, 'Bayar iuran'));
    await tap(tester, find.text('4 minggu'));
    await tap(tester, find.text('Bayar tunai Rp40.000'));
    expect(find.text('Tinggal bayar ke pengurus'), findsOneWidget);

    await tap(tester, find.text('Kembali ke beranda'));
    expect(find.text('Menunggu konfirmasi pengurus RT.'), findsOneWidget);
  });

  testWidgets('sesi lama langsung masuk ke beranda', (tester) async {
    await start(tester, auth: FakeAuthService(isSignedIn: true));
    expect(find.text('Halo, Sari'), findsOneWidget);
  });

  testWidgets('tanpa internet bisa dicoba lagi', (tester) async {
    final repository = FakeResidentRepository()..isOffline = true;
    await start(
      tester,
      auth: FakeAuthService(isSignedIn: true),
      repository: repository,
    );
    expect(find.text('Tidak ada internet.'), findsOneWidget);
    repository.isOffline = false;
    await tap(tester, find.text('Coba lagi'));
    expect(find.text('Halo, Sari'), findsOneWidget);
  });

  testWidgets('warga baru wajib isi nama, alamat, dan titik rumah', (
    tester,
  ) async {
    await start(tester, repository: FakeResidentRepository(hasHome: false));
    await signIn(tester);
    await tap(tester, find.text('Simpan titik rumah'));
    expect(find.text('Nama belum diisi.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('name')), 'Dewi Lestari');
    await tester.enterText(find.byKey(const Key('address')), 'Jl. Mawar 1');
    await tap(tester, find.text('Simpan titik rumah'));
    expect(find.text('Tandai rumah kamu di peta dulu.'), findsOneWidget);

    await tester.ensureVisible(find.byType(HomePointMap));
    await tester.pumpAndSettle();
    // Tiga ketukan pertama memperbesar peta, yang keempat memasang titik.
    for (var i = 0; i < 4; i++) {
      expect(find.byIcon(Icons.location_on), findsNothing);
      await tester.tapAt(tester.getCenter(find.byType(HomePointMap)));
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }
    expect(find.byIcon(Icons.location_on), findsNWidgets(2));
    await tap(tester, find.text('Simpan titik rumah'));
    expect(find.text('Halo, Dewi'), findsOneWidget);
    expect(find.textContaining('Menunggu dicek admin'), findsOneWidget);
    expect(find.text('Belum\nada jadwal'), findsOneWidget);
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

  testWidgets('rumah bermasalah bisa memanggil petugas lagi', (tester) async {
    final repository = FakeResidentRepository()
      ..history = [PickupRecord(time: now(), problem: 'Pagar terkunci')];
    await start(tester, repository: repository);
    await signIn(tester);
    expect(find.text('Pagar terkunci'), findsWidgets);
    await tap(tester, find.text('Sekarang sudah bisa diangkut'));
    expect(repository.repickupRequests, 1);
    expect(find.text('Petugas sudah diberi tahu.'), findsOneWidget);
  });

  testWidgets('pesan yang gagal terkirim tidak hilang', (tester) async {
    final repository = FakeResidentRepository();
    await start(tester, repository: repository);
    await signIn(tester);
    await tap(tester, tab('Pesan'));
    await tester.enterText(find.byKey(const Key('message')), 'Halo');
    repository.isOffline = true;
    await tap(tester, find.byTooltip('Kirim'));
    expect(find.text('Tidak ada internet.'), findsOneWidget);
    expect(find.text('Halo'), findsOneWidget);
  });

  testWidgets('notifikasi, profil, dan keluar', (tester) async {
    await start(tester);
    await signIn(tester);
    await tap(tester, find.byTooltip('Notifikasi, 2 belum dibaca'));
    await tap(tester, find.text('Iuran belum dibayar'));
    expect(find.text('Untuk berapa lama?'), findsOneWidget);

    await tap(tester, tab('Beranda'));
    await tap(tester, find.byTooltip('Profil'));
    await tap(tester, find.text('Balasan dari admin'));
    final tile = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Balasan dari admin'),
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
