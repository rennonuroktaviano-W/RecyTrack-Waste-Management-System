import 'package:flutter/foundation.dart';

import '../../services/officer_repository.dart';
import '../../shared/models/officer_models.dart';

enum OfficerStep { detail, photo, problem, finished }

enum OfficerSetting {
  sound('Suara notifikasi'),
  vibration('Getar saat ada pesan');

  const OfficerSetting(this.label);

  final String label;
}

class OfficerController extends ChangeNotifier {
  OfficerController({required this.repository, required this.now}) {
    _load();
  }

  final OfficerRepository repository;
  final DateTime Function() now;

  static const problems = [
    'Pagar terkunci',
    'Tidak ada sampah',
    'Jalan tertutup',
    'Alamat tidak ketemu',
  ];

  late Officer officer;
  late List<String> roads;
  late List<PickupStop> stops;
  late List<OfficerNotice> notices;
  late int selectedIndex;
  late OfficerStep step;
  late bool showList;
  late Set<OfficerSetting> settings;

  void _load() {
    officer = repository.loadOfficer();
    roads = repository.loadRoads();
    stops = repository.loadStops();
    notices = repository.loadNotices();
    selectedIndex = 0;
    step = OfficerStep.detail;
    showList = false;
    settings = OfficerSetting.values.toSet();
    _selectNext();
  }

  PickupStop get selected => stops[selectedIndex];

  int get handledCount =>
      stops.where((stop) => stop.status != StopStatus.pending).length;

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  void _selectNext() {
    final next = stops.indexWhere((stop) => stop.status == StopStatus.pending);
    if (next < 0) {
      step = OfficerStep.finished;
    } else {
      selectedIndex = next;
      step = OfficerStep.detail;
    }
  }

  void _update(PickupStop stop) {
    stops = [
      for (final (index, item) in stops.indexed)
        index == selectedIndex ? stop : item,
    ];
  }

  void select(int index) {
    selectedIndex = index;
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

  void completeSelected() {
    _update(selected.withStatus(StopStatus.done));
    _selectNext();
    notifyListeners();
  }

  void reportProblem(String problem) {
    _update(selected.withStatus(StopStatus.problem, problem: problem));
    _selectNext();
    notifyListeners();
  }

  /// Rumah bermasalah yang sekarang sudah bisa diangkut.
  void reopenSelected() {
    _update(selected.withStatus(StopStatus.pending));
    step = OfficerStep.detail;
    notifyListeners();
  }

  void openNotice(OfficerNotice notice) {
    notices = [
      for (final item in notices)
        identical(item, notice) ? item.markRead() : item,
    ];
    switch (notice.target) {
      case OfficerNoticeTarget.stop:
        selectedIndex = notice.stopIndex!;
        step = OfficerStep.detail;
        showList = false;
      case OfficerNoticeTarget.list:
        showList = true;
      case OfficerNoticeTarget.profile:
        break;
    }
    notifyListeners();
  }

  void markAllRead() {
    notices = [for (final notice in notices) notice.markRead()];
    notifyListeners();
  }

  void toggleSetting(OfficerSetting setting) {
    settings = settings.contains(setting)
        ? settings.difference({setting})
        : {...settings, setting};
    notifyListeners();
  }

  void signOut() {
    _load();
    notifyListeners();
  }
}
