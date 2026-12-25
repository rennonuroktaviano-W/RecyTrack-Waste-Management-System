import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/validators.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';

class OfficerLoginPage extends StatefulWidget {
  const OfficerLoginPage({super.key});

  @override
  State<OfficerLoginPage> createState() => _OfficerLoginPageState();
}

class _OfficerLoginPageState extends State<OfficerLoginPage> {
  final _form = GlobalKey<FormState>();

  void _signIn() {
    if (!_form.currentState!.validate()) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.officerRoute,
      (_) => false,
    );
  }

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
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      TextFormField(
                        key: const Key('officer-id'),
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            validateRequired(value, 'ID petugas'),
                        decoration: const InputDecoration(
                          labelText: 'ID petugas',
                          hintText: 'PTG-000',
                        ),
                      ),
                      TextFormField(
                        key: const Key('officer-pin'),
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        validator: (value) => validateCode(value ?? '') == null
                            ? null
                            : 'PIN harus 6 angka.',
                        onFieldSubmitted: (_) => _signIn(),
                        decoration: const InputDecoration(labelText: 'PIN'),
                      ),
                      FilledButton(
                        onPressed: _signIn,
                        child: const Text('Mulai kerja'),
                      ),
                      Text(
                        'Mode contoh: isi ID dan 6 angka apa saja.',
                        textAlign: TextAlign.center,
                        style: text.bodyMedium!.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
