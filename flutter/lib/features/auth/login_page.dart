import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/validators.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/illustration.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _sendCode() {
    final error = validatePhone(_phone.text);
    setState(() {
      _error = error;
      _codeSent = error == null;
    });
  }

  void _signIn() {
    final error = validateCode(_code.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  void _changeNumber() => setState(() {
    _codeSent = false;
    _error = null;
    _code.clear();
  });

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: _codeSent ? _codeForm(text) : _phoneForm(text),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _phoneForm(TextTheme text) => [
    Text('Masuk', style: text.headlineLarge),
    TextField(
      key: const Key('phone'),
      controller: _phone,
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumber],
      onSubmitted: (_) => _sendCode(),
      decoration: InputDecoration(
        labelText: 'Nomor WhatsApp',
        hintText: '08xx xxxx xxxx',
        errorText: _error,
      ),
    ),
    FilledButton(onPressed: _sendCode, child: const Text('Kirim kode')),
    const SizedBox(height: 8),
    FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.ink,
      ),
      onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
      child: const Text('Belum punya akun? Daftar'),
    ),
    TextButton(
      onPressed: () => Navigator.pushNamed(context, AppRoutes.officerLogin),
      child: const Text('Masuk sebagai petugas'),
    ),
  ];

  List<Widget> _codeForm(TextTheme text) => [
    Text('Masukkan kode', style: text.headlineLarge),
    const Text('Mode contoh: kode tidak dikirim. Isi 6 angka apa saja.'),
    TextField(
      key: const Key('code'),
      controller: _code,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      onSubmitted: (_) => _signIn(),
      decoration: InputDecoration(
        labelText: 'Kode',
        hintText: '000000',
        errorText: _error,
      ),
    ),
    FilledButton(onPressed: _signIn, child: const Text('Masuk')),
    TextButton(onPressed: _changeNumber, child: const Text('Ganti nomor')),
  ];
}
