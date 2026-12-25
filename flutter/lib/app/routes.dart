import 'package:flutter/material.dart';

import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/notifications/notifications_page.dart';
import '../features/officer/officer_login_page.dart';
import '../features/officer/officer_notifications_page.dart';
import '../features/officer/officer_profile_page.dart';
import '../features/officer/officer_route_page.dart';
import '../features/profile/profile_page.dart';
import 'home_shell.dart';
import 'start_page.dart';

abstract final class AppRoutes {
  static const start = '/';
  static const login = '/masuk';
  static const register = '/daftar';
  static const home = '/beranda';
  static const notifications = '/notifikasi';
  static const profile = '/profil';
  static const officerLogin = '/petugas/masuk';
  static const officerRoute = '/petugas/rute';
  static const officerNotifications = '/petugas/notifikasi';
  static const officerProfile = '/petugas/profil';

  static final Map<String, WidgetBuilder> builders = {
    start: (_) => const StartPage(),
    login: (_) => const LoginPage(),
    register: (_) => const RegisterPage(),
    home: (_) => const HomeShell(),
    notifications: (_) => const NotificationsPage(),
    profile: (_) => const ProfilePage(),
    officerLogin: (_) => const OfficerLoginPage(),
    officerRoute: (_) => const OfficerRoutePage(),
    officerNotifications: (_) => const OfficerNotificationsPage(),
    officerProfile: (_) => const OfficerProfilePage(),
  };
}
