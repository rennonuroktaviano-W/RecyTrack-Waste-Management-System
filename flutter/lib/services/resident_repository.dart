import 'package:latlong2/latlong.dart';

import '../shared/models/resident_models.dart';

abstract interface class ResidentRepository {
  /// Null jika warga belum mendaftarkan rumah.
  Future<ResidentData?> load();

  Future<void> saveHome({
    required String name,
    required String address,
    required String landmark,
    required LatLng point,
  });

  Future<void> requestCashPayment(int weeks);

  /// Memberi tahu petugas bahwa rumah bermasalah sudah bisa diangkut.
  Future<void> requestRepickup();

  Future<void> sendMessage(String text);
  Future<void> markNoticesRead(List<String> ids);
  Future<void> setReminder(Reminder reminder, {required bool enabled});
}
