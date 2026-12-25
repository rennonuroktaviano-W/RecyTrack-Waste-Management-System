import 'dart:typed_data';

import '../shared/models/officer_models.dart';

abstract interface class OfficerRepository {
  Future<OfficerData> load();
  Future<void> complete(String stopId, Uint8List jpeg);
  Future<void> reportProblem(String stopId, String problem);

  /// Rumah bermasalah yang sekarang sudah bisa diangkut.
  Future<void> reopen(String stopId);
  Future<void> markNoticesRead(List<String> ids);
}
