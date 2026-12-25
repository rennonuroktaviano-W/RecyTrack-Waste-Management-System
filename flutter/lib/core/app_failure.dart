import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Kegagalan dengan pesan yang siap ditampilkan ke pengguna.
class AppFailure implements Exception {
  const AppFailure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'AppFailure: $message ${cause ?? ''}';
}

/// Beberapa permintaan paralel yang gagal melempar [ParallelWaitError], bukan
/// [Exception]. Di sini diubah supaya bisa ditangani seperti kegagalan lain.
Future<T> loadTogether<T>(Future<T> Function() load) async {
  try {
    return await load();
  } on ParallelWaitError catch (error) {
    throw AppFailure('Data belum bisa dimuat. Periksa internet.', cause: error);
  }
}

/// Kode PostgreSQL untuk pesan yang ditulis sendiri di database.
const _raisedInDatabase = 'P0001';

String failureMessage(Object error) => switch (error) {
  AppFailure(:final message) => message,
  AuthException(code: 'otp_expired') => 'Kode salah atau sudah kedaluwarsa.',
  AuthException(code: 'otp_disabled' || 'signup_disabled') =>
    'Nomor ini belum didaftarkan pengurus.',
  AuthException(
    code: 'over_sms_send_rate_limit' || 'over_request_rate_limit',
  ) =>
    'Terlalu banyak percobaan. Tunggu sebentar.',
  AuthException(code: 'phone_provider_disabled' || 'sms_send_failed') =>
    'Kode belum bisa dikirim. Hubungi pengurus.',
  PostgrestException(code: _raisedInDatabase, :final message) => message,
  _ => 'Belum berhasil. Periksa internet, lalu coba lagi.',
};
