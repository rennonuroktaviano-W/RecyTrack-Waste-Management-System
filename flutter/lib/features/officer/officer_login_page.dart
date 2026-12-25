import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';
import '../auth/phone_login_form.dart';

class OfficerLoginPage extends StatelessWidget {
  const OfficerLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ColorHeader(
              color: AppColors.green,
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: HeaderBackButton(),
                  ),
                  Text('RecyTrack', style: text.displayMedium),
                  Text('Aplikasi petugas', style: text.titleMedium),
                  const SizedBox(height: 20),
                  Illustration.truck.image(width: 230),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: PhoneLoginForm(
                  submitLabel: 'Mulai kerja',
                  onSignedIn: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.officerRoute,
                    (_) => false,
                  ),
                  phoneFooter: [
                    Text(
                      'Pakai nomor yang sudah didaftarkan pengurus.',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium!.copyWith(color: AppColors.muted),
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
