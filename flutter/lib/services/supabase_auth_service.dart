import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';

class SupabaseAuthService implements AuthService {
  const SupabaseAuthService(this._client);

  final SupabaseClient _client;

  static String _international(String phone) =>
      phone.replaceAll(RegExp(r'[\s-]'), '').replaceFirst('0', '+62');

  @override
  bool get isSignedIn => _client.auth.currentSession != null;

  @override
  Future<void> sendCode(String phone, {required bool allowNewAccount}) =>
      _client.auth.signInWithOtp(
        phone: _international(phone),
        shouldCreateUser: allowNewAccount,
        channel: OtpChannel.whatsapp,
      );

  @override
  Future<void> verifyCode(String phone, String code) => _client.auth.verifyOTP(
    phone: _international(phone),
    token: code.trim(),
    type: OtpType.sms,
  );

  /// Hanya menentukan layar. Hak akses datanya dijaga di database.
  @override
  Future<UserRole> loadRole() async {
    final row = await _client
        .from('profiles')
        .select('role')
        .eq('id', _client.auth.currentUser!.id)
        .single();
    return UserRole.values.byName(row['role'] as String);
  }

  @override
  Future<void> signOut() => _client.auth.signOut(scope: SignOutScope.local);
}
