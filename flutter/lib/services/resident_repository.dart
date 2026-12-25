import '../shared/models/resident_models.dart';

/// Sumber data Warga. Nanti diganti implementasi API tanpa mengubah layar.
abstract interface class ResidentRepository {
  int get weeklyFee;
  Resident loadResident();
  PickupSchedule loadSchedule();
  List<PickupRecord> loadHistory();
  List<ChatMessage> loadMessages();
  List<Notice> loadNotices();
}
