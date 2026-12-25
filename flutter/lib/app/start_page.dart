import 'package:flutter/material.dart';

import '../core/app_failure.dart';
import '../core/auth_scope.dart';
import '../core/resident_scope.dart';
import '../features/officer/officer_scope.dart';
import '../services/auth_service.dart';
import '../shared/widgets/illustration.dart';
import '../shared/widgets/motion.dart';
import 'routes.dart';

/// Memilih layar pertama sesuai status masuk dan peran akun.
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    setState(() => _error = null);
    try {
      final route = await _findRoute();
      if (mounted) Navigator.pushReplacementNamed(context, route);
    } on Exception catch (error) {
      debugPrint('$error');
      if (mounted) setState(() => _error = failureMessage(error));
    }
  }

  Future<String> _findRoute() async {
    final auth = AuthScope.read(context);
    final resident = ResidentScope.read(context);
    final officer = OfficerScope.read(context);
    if (!auth.isSignedIn) return AppRoutes.login;
    switch (await auth.loadRole()) {
      case UserRole.resident:
        await resident.start();
        return resident.hasHome ? AppRoutes.home : AppRoutes.register;
      case UserRole.officer:
        await officer.start();
        return AppRoutes.officerRoute;
      case UserRole.admin:
        throw const AppFailure('Akun pengurus dipakai di Web Admin.');
    }
  }

  Future<void> _signOut() async {
    await AuthScope.read(context).signOut();
    await _open();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              spacing: 16,
              children: [
                if (error == null)
                  Bobbing(child: Illustration.truck.image(width: 200))
                else
                  Illustration.truck.image(width: 200),
                if (error == null)
                  const Text('Memuat data...')
                else ...[
                  Text(error, textAlign: TextAlign.center),
                  FilledButton(
                    onPressed: _open,
                    child: const Text('Coba lagi'),
                  ),
                  TextButton(onPressed: _signOut, child: const Text('Keluar')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
