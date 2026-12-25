import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import '../../shared/widgets/motion.dart';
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
                  Entrance.pop(
                    child: Text('RecyTrack', style: text.displayMedium),
                  ),
                  Text(
                    'Sampah rumah diangkut tepat jadwal',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 24),
                  Entrance.drive(
                    index: 2,
                    child: Illustration.truck.image(width: 230),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: PhoneLoginForm(
                  submitLabel: 'Masuk',
                  allowNewAccount: true,
                  phoneFooter: [
                    const Text(
                      'Belum punya akun? Nomor baru langsung didaftarkan.',
                      textAlign: TextAlign.center,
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
