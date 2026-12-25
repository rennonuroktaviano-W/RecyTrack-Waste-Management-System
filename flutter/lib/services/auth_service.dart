enum UserRole { resident, officer, admin }

abstract interface class AuthService {
  bool get isSignedIn;

  /// Nomor ditulis seperti kebiasaan di Indonesia, diawali 08.
  Future<void> sendCode(String phone, {required bool allowNewAccount});
  Future<void> verifyCode(String phone, String code);
  Future<UserRole> loadRole();
  Future<void> signOut();
}
