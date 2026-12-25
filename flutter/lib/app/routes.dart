import 'package:flutter/material.dart';

import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/notifications/notifications_page.dart';
import '../features/profile/profile_page.dart';
import 'home_shell.dart';

abstract final class AppRoutes {
  static const login = '/masuk';
  static const register = '/daftar';
  static const home = '/beranda';
  static const notifications = '/notifikasi';
  static const profile = '/profil';

  static final Map<String, WidgetBuilder> builders = {
    login: (_) => const LoginPage(),
    register: (_) => const RegisterPage(),
    home: (_) => const HomeShell(),
    notifications: (_) => const NotificationsPage(),
    profile: (_) => const ProfilePage(),
  };
}
