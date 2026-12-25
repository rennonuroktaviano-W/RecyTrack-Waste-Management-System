import '../shared/models/officer_models.dart';

/// Sumber data Petugas. Nanti diganti implementasi API tanpa mengubah layar.
abstract interface class OfficerRepository {
  Officer loadOfficer();
  List<String> loadRoads();
  List<PickupStop> loadStops();
  List<OfficerNotice> loadNotices();
}
