import 'package:recytrack/core/app_failure.dart';
import 'package:recytrack/services/auth_service.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({this.role = UserRole.resident, this.isSignedIn = false});

  static const validCode = '123456';

  UserRole role;

  @override
  bool isSignedIn;

  @override
  Future<void> sendCode(String phone, {required bool allowNewAccount}) async {}

  @override
  Future<void> verifyCode(String phone, String code) async {
    if (code != validCode) throw const AppFailure('Kode salah.');
    isSignedIn = true;
  }

  @override
  Future<UserRole> loadRole() async => role;

  @override
  Future<void> signOut() async => isSignedIn = false;
}
