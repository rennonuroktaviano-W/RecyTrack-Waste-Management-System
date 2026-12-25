import 'package:flutter/material.dart';

import '../core/auth_scope.dart';
import '../core/resident_scope.dart';
import '../features/officer/officer_controller.dart';
import '../features/officer/officer_scope.dart';
import '../services/auth_service.dart';
import '../shared/resident_controller.dart';
import 'routes.dart';
import 'theme.dart';

class RecyTrackApp extends StatelessWidget {
  const RecyTrackApp({
    super.key,
    required this.auth,
    required this.controller,
    required this.officer,
    this.theme,
  });

  final AuthService auth;
  final ResidentController controller;
  final OfficerController officer;
  final ThemeData? theme;

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      auth: auth,
      child: ResidentScope(
        controller: controller,
        child: OfficerScope(
          controller: officer,
          child: MaterialApp(
            title: 'RecyTrack',
            debugShowCheckedModeBanner: false,
            theme: theme ?? AppTheme.light(),
            initialRoute: AppRoutes.start,
            routes: AppRoutes.builders,
          ),
        ),
      ),
    );
  }
}
