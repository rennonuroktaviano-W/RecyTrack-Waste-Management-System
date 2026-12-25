import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_failure.dart';
import '../core/formatters.dart';
import '../shared/models/resident_models.dart';
import 'resident_repository.dart';

class SupabaseResidentRepository implements ResidentRepository {
  const SupabaseResidentRepository(this._client);

  final SupabaseClient _client;

  static const _historyLimit = 20;
  static const _messageLimit = 200;
  static const _noticeLimit = 50;
  static const _photoLinkSeconds = 3600;

  String get _userId => _client.auth.currentUser!.id;

  @override
  Future<ResidentData?> load() => loadTogether(_load);

  Future<ResidentData?> _load() async {
    final house = await _client
        .from('houses')
        .select(
          'id, area_id, address, landmark, latitude, longitude, verified_at',
        )
        .eq('resident_id', _userId)
        .maybeSingle();
    if (house == null) return null;

    final houseId = house['id'] as String;
    final areaId = house['area_id'] as String?;
    final (
      profiles,
      area,
      bills,
      payments,
      history,
      messages,
      notices,
      muted,
    ) = await (
      _client.from('profiles').select('id, full_name'),
      _loadArea(areaId),
      _client
          .from('bills')
          .select('week_start, amount, payment_id')
          .eq('house_id', houseId)
          .order('week_start', ascending: true),
      _client.from('payments').select('id, status').eq('house_id', houseId),
      _loadHistory(houseId),
      _client
          .from('messages')
          .select('sender_id, body')
          .eq('resident_id', _userId)
          .order('created_at')
          .limit(_messageLimit),
      _client
          .from('notifications')
          .select('id, kind, title, body, read_at, created_at')
          .order('created_at')
          .limit(_noticeLimit),
      _client.from('notification_settings').select('kind').eq('enabled', false),
    ).wait;

    final names = {
      for (final row in profiles)
        row['id'] as String: row['full_name'] as String,
    };
    final paymentStatus = {
      for (final row in payments) row['id']: row['status'],
    };
    return ResidentData(
      resident: Resident(
        name: names[_userId] ?? '',
        address: house['address'] as String,
        landmark: house['landmark'] as String,
        point: LatLng(
          (house['latitude'] as num).toDouble(),
          (house['longitude'] as num).toDouble(),
        ),
        isVerified: house['verified_at'] != null,
      ),
      area: area?.details['name'] as String?,
      weeklyFee: area?.details['weekly_fee'] as int?,
      schedule: area == null || area.schedules.isEmpty
          ? null
          : PickupSchedule(
              weekdays: {
                for (final row in area.schedules) row['weekday'] as int,
              },
              start: _parseTime(area.details['pickup_start'] as String),
              end: _parseTime(area.details['pickup_end'] as String),
              officer: names[area.schedules.first['officer_id']] ?? 'Petugas',
            ),
      bills: [
        for (final row in bills)
          Bill(
            weekStart: DateTime.parse(row['week_start'] as String),
            amount: row['amount'] as int,
            status: switch (paymentStatus[row['payment_id']]) {
              'paid' => BillStatus.paid,
              'pending' => BillStatus.waitingConfirmation,
              _ => BillStatus.due,
            },
          ),
      ],
      history: history,
      messages: [
        for (final row in messages.reversed)
          ChatMessage(
            text: row['body'] as String,
            fromResident: row['sender_id'] == _userId,
          ),
      ],
      notices: [for (final row in notices) ?_notice(row)],
      mutedReminders: {
        for (final row in muted) ?Reminder.values.asNameMap()[row['kind']],
      },
    );
  }

  Future<
    ({Map<String, dynamic> details, List<Map<String, dynamic>> schedules})?
  >
  _loadArea(String? id) async {
    if (id == null) return null;
    final (details, schedules) = await (
      _client
          .from('areas')
          .select('name, pickup_start, pickup_end, weekly_fee')
          .eq('id', id)
          .single(),
      _client
          .from('schedules')
          .select('weekday, officer_id')
          .eq('area_id', id)
          .order('weekday', ascending: true),
    ).wait;
    return (details: details, schedules: schedules);
  }

  Future<List<PickupRecord>> _loadHistory(String houseId) async {
    final rows = await _client
        .from('pickups')
        .select('handled_at, problem, photo_path')
        .eq('house_id', houseId)
        .neq('status', 'pending')
        .order('service_date')
        .limit(_historyLimit);
    final latestPhoto = rows.firstOrNull?['photo_path'] as String?;
    final photoUrl = latestPhoto == null ? null : await _photoUrl(latestPhoto);
    return [
      for (final (index, row) in rows.indexed)
        PickupRecord(
          time: DateTime.parse(row['handled_at'] as String).toLocal(),
          problem: row['problem'] as String?,
          photoUrl: index == 0 ? photoUrl : null,
        ),
    ];
  }

  /// Riwayat tetap tampil walau fotonya gagal dibuka.
  Future<String?> _photoUrl(String path) async {
    try {
      return await _client.storage
          .from('pickup-proofs')
          .createSignedUrl(path, _photoLinkSeconds);
    } on StorageException {
      return null;
    }
  }

  static Notice? _notice(Map<String, dynamic> row) {
    final target = switch (row['kind']) {
      'done' => NoticeTarget.history,
      'message' => NoticeTarget.chat,
      'billing' => NoticeTarget.billing,
      _ => null,
    };
    if (target == null) return null;
    final time = DateTime.parse(row['created_at'] as String).toLocal();
    return Notice(
      id: row['id'] as String,
      title: row['title'] as String,
      body: row['body'] as String,
      when: '${formatDayDate(time)}, ${formatTime(time)}',
      target: target,
      isRead: row['read_at'] != null,
    );
  }

  static Duration _parseTime(String value) {
    final [hours, minutes, ...] = value.split(':');
    return Duration(hours: int.parse(hours), minutes: int.parse(minutes));
  }

  @override
  Future<void> saveHome({
    required String name,
    required String address,
    required String landmark,
    required LatLng point,
  }) async {
    // Nama lebih dulu, karena notifikasi rumah baru ke admin memuat nama.
    await _client
        .from('profiles')
        .update({'full_name': name})
        .eq('id', _userId);
    final values = {
      'address': address,
      'landmark': landmark,
      'latitude': point.latitude,
      'longitude': point.longitude,
    };
    final houses = _client.from('houses');
    final existing = await houses
        .select('id')
        .eq('resident_id', _userId)
        .maybeSingle();
    if (existing == null) {
      await houses.insert({'resident_id': _userId, ...values});
    } else {
      await houses.update(values).eq('id', existing['id'] as String);
    }
  }

  @override
  Future<void> requestCashPayment(int weeks) =>
      _client.rpc<void>('request_cash_payment', params: {'p_weeks': weeks});

  @override
  Future<void> requestRepickup() =>
      _client.rpc<void>('request_repickup', params: const {});

  @override
  Future<void> sendMessage(String text) =>
      _client.from('messages').insert({'resident_id': _userId, 'body': text});

  @override
  Future<void> markNoticesRead(List<String> ids) => _client
      .from('notifications')
      .update({'read_at': DateTime.now().toUtc().toIso8601String()})
      .inFilter('id', ids);

  @override
  Future<void> setReminder(Reminder reminder, {required bool enabled}) =>
      _client.from('notification_settings').upsert({
        'profile_id': _userId,
        'kind': reminder.name,
        'enabled': enabled,
      });
}
