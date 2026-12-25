import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import 'phone_login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ColorHeader(
              color: AppColors.yellow,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Text('RecyTrack', style: text.displayMedium),
                  Text(
                    'Sampah rumah diangkut tepat jadwal',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 24),
                  Illustration.truck.image(width: 230),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: PhoneLoginForm(
                  submitLabel: 'Masuk',
                  onSignedIn: () =>
                      Navigator.pushReplacementNamed(context, AppRoutes.home),
                  phoneFooter: [
                    const SizedBox(height: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: AppColors.ink,
                      ),
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.register),
                      child: const Text('Belum punya akun? Daftar'),
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.officerLogin),
                      child: const Text('Masuk sebagai petugas'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
