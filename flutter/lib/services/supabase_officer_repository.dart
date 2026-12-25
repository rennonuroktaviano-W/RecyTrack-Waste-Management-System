import 'dart:typed_data';

import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_failure.dart';
import '../core/formatters.dart';
import '../shared/models/officer_models.dart';
import 'officer_repository.dart';

class SupabaseOfficerRepository implements OfficerRepository {
  const SupabaseOfficerRepository(this._client);

  final SupabaseClient _client;

  static const _noticeLimit = 50;
  static const _jakartaOffset = Duration(hours: 7);

  String get _userId => _client.auth.currentUser!.id;

  /// Rute memakai tanggal Jakarta, sama seperti di database.
  static String _today() => DateTime.now()
      .toUtc()
      .add(_jakartaOffset)
      .toIso8601String()
      .substring(0, 10);

  @override
  Future<OfficerData> load() => loadTogether(_load);

  Future<OfficerData> _load() async {
    final (profiles, areas, schedules, pickups, houses, notices) = await (
      _client.from('profiles').select('id, full_name, officer_code'),
      _client.from('areas').select('id, name'),
      _client
          .from('schedules')
          .select('area_id, weekday')
          .eq('officer_id', _userId)
          .order('weekday', ascending: true),
      _client
          .from('pickups')
          .select('id, house_id, status, problem')
          .eq('officer_id', _userId)
          .eq('service_date', _today()),
      _client
          .from('houses')
          .select(
            'id, resident_id, area_id, address, landmark, latitude, longitude, '
            'route_order',
          ),
      _client
          .from('notifications')
          .select('id, title, body, target_id, read_at, created_at')
          .order('created_at')
          .limit(_noticeLimit),
    ).wait;

    final profileOf = {for (final row in profiles) row['id']: row};
    final areaOf = {for (final row in areas) row['id']: row['name'] as String};
    final houseOf = {for (final row in houses) row['id']: row};
    final daysOf = <String, List<String>>{};
    for (final row in schedules) {
      (daysOf[areaOf[row['area_id']] ?? ''] ??= []).add(
        weekdayName(row['weekday'] as int),
      );
    }
    final route = [
      for (final pickup in pickups)
        if (houseOf[pickup['house_id']] case final house?)
          (pickup: pickup, house: house),
    ]..sort((a, b) => _compareHouses(a.house, b.house));

    return OfficerData(
      officer: Officer(
        name: profileOf[_userId]?['full_name'] as String? ?? '',
        code: profileOf[_userId]?['officer_code'] as String?,
        areas: [
          for (final MapEntry(key: name, value: days) in daysOf.entries)
            WorkArea(name, days.join(', ')),
        ],
      ),
      stops: [
        for (final (:pickup, :house) in route)
          PickupStop(
            id: pickup['id'] as String,
            address: house['address'] as String,
            landmark: house['landmark'] as String,
            resident:
                profileOf[house['resident_id']]?['full_name'] as String? ?? '',
            area: areaOf[house['area_id']] ?? '',
            point: LatLng(
              (house['latitude'] as num).toDouble(),
              (house['longitude'] as num).toDouble(),
            ),
            status: StopStatus.values.byName(pickup['status'] as String),
            problem: pickup['problem'] as String?,
          ),
      ],
      notices: [
        for (final row in notices)
          OfficerNotice(
            id: row['id'] as String,
            title: row['title'] as String,
            body: row['body'] as String,
            when: _formatWhen(row['created_at'] as String),
            stopId: row['target_id'] as String?,
            isRead: row['read_at'] != null,
          ),
      ],
    );
  }

  static String _formatWhen(String value) {
    final time = DateTime.parse(value).toLocal();
    return '${formatDayDate(time)}, ${formatTime(time)}';
  }

  /// Urutan dari admin dulu, lalu alamat dengan nomor dibaca sebagai angka.
  static int _compareHouses(Map<String, dynamic> a, Map<String, dynamic> b) {
    const last = 1 << 30;
    final order = (a['route_order'] as int? ?? last).compareTo(
      b['route_order'] as int? ?? last,
    );
    return order != 0 ? order : _addressKey(a).compareTo(_addressKey(b));
  }

  static String _addressKey(Map<String, dynamic> house) =>
      (house['address'] as String).toLowerCase().replaceAllMapped(
        RegExp(r'\d+'),
        (match) => match[0]!.padLeft(8, '0'),
      );

  Future<void> _update(
    String stopId,
    StopStatus status, {
    String? problem,
    String? photoPath,
  }) async {
    final rows = await _client
        .from('pickups')
        .update({
          'status': status.name,
          'problem': problem,
          'photo_path': photoPath,
        })
        .eq('id', stopId)
        .select('id');
    // Database diam-diam menolak rute yang bukan hari ini.
    if (rows.isEmpty) {
      throw const AppFailure('Rute ini sudah berganti. Muat ulang dulu.');
    }
  }

  @override
  Future<void> complete(String stopId, Uint8List jpeg) async {
    final path = '$stopId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage
        .from('pickup-proofs')
        .uploadBinary(
          path,
          jpeg,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
    await _update(stopId, StopStatus.done, photoPath: path);
  }

  @override
  Future<void> reportProblem(String stopId, String problem) =>
      _update(stopId, StopStatus.problem, problem: problem);

  @override
  Future<void> reopen(String stopId) => _update(stopId, StopStatus.pending);

  @override
  Future<void> markNoticesRead(List<String> ids) => _client
      .from('notifications')
      .update({'read_at': DateTime.now().toUtc().toIso8601String()})
      .inFilter('id', ids);
}
