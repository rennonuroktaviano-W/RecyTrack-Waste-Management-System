import 'package:flutter/foundation.dart';

import '../../services/officer_repository.dart';
import '../../shared/models/officer_models.dart';

enum OfficerStep { detail, photo, problem, finished }

class OfficerController extends ChangeNotifier {
  OfficerController({
    required this.repository,
    required this.takePhoto,
    required this.now,
  });

  final OfficerRepository repository;

  /// Null jika petugas membatalkan kamera.
  final Future<Uint8List?> Function() takePhoto;
  final DateTime Function() now;

  static const problems = [
    'Pagar terkunci',
    'Tidak ada sampah',
    'Jalan tertutup',
    'Alamat tidak ketemu',
  ];

  OfficerData _data = const OfficerData(
    officer: Officer(name: '', areas: []),
  );
  String? _selectedId;
  OfficerStep step = OfficerStep.finished;
  bool showList = false;
  bool isBusy = false;

  Officer get officer => _data.officer;
  List<PickupStop> get stops => _data.stops;
  List<OfficerNotice> get notices => _data.notices;

  /// Null jika rute kosong atau sudah selesai.
  PickupStop? get selected => step == OfficerStep.finished
      ? null
      : stops.where((stop) => stop.id == _selectedId).firstOrNull;

  int get handledCount =>
      stops.where((stop) => stop.status != StopStatus.pending).length;

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  /// Memulai sesi baru setelah masuk.
  Future<void> start() async {
    _data = await repository.load();
    showList = false;
    _selectNext();
    notifyListeners();
  }

  /// Memuat ulang tanpa memindahkan rumah yang sedang dibuka.
  Future<void> refresh() async {
    if (isBusy) return;
    final data = await repository.load();
    if (isBusy) return;
    _data = data;
    final isRouteChanged =
        step != OfficerStep.finished && selected == null ||
        step == OfficerStep.finished && handledCount < stops.length;
    if (isRouteChanged) _selectNext();
    notifyListeners();
  }

  /// Ketukan kedua diabaikan selama yang pertama belum selesai.
  Future<void> _change(
    Future<void> Function() action, {
    required VoidCallback onDone,
  }) async {
    if (isBusy) return;
    isBusy = true;
    notifyListeners();
    try {
      await action();
      _data = await repository.load();
      onDone();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  void _selectNext() {
    final next = stops
        .where((stop) => stop.status == StopStatus.pending)
        .firstOrNull;
    _selectedId = next?.id;
    step = next == null ? OfficerStep.finished : OfficerStep.detail;
  }

  void select(PickupStop stop) {
    if (isBusy) return;
    _selectedId = stop.id;
    step = OfficerStep.detail;
    showList = false;
    notifyListeners();
  }

  void openStep(OfficerStep value) {
    step = value;
    notifyListeners();
  }

  void toggleList() {
    showList = !showList;
    notifyListeners();
  }

  void goToNext() {
    _selectNext();
    notifyListeners();
  }

  Future<void> completeSelected() async {
    final stop = selected!;
    final photo = await takePhoto();
    if (photo == null) return;
    await _change(
      () => repository.complete(stop.id, photo),
      onDone: _selectNext,
    );
  }

  Future<void> reportProblem(String problem) => _change(
    () => repository.reportProblem(selected!.id, problem),
    onDone: _selectNext,
  );

  Future<void> reopenSelected() => _change(
    () => repository.reopen(selected!.id),
    onDone: () => step = OfficerStep.detail,
  );

  Future<void> openNotice(OfficerNotice notice) async {
    final stop = stops.where((stop) => stop.id == notice.stopId).firstOrNull;
    if (stop != null) select(stop);
    if (notice.isRead) return;
    await _markRead([notice]);
  }

  Future<void> markAllRead() =>
      _markRead(notices.where((notice) => !notice.isRead));

  Future<void> _markRead(Iterable<OfficerNotice> items) => _change(
    () => repository.markNoticesRead([for (final item in items) item.id]),
    onDone: () {},
  );
}
