import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/validators.dart';

/// Formulir masuk dua langkah: nomor WhatsApp, lalu kode 6 angka.
class PhoneLoginForm extends StatefulWidget {
  const PhoneLoginForm({
    super.key,
    required this.submitLabel,
    required this.onSignedIn,
    this.phoneFooter = const [],
  });

  final String submitLabel;
  final VoidCallback onSignedIn;

  /// Isi tambahan di bawah tombol kirim kode.
  final List<Widget> phoneFooter;

  @override
  State<PhoneLoginForm> createState() => _PhoneLoginFormState();
}

class _PhoneLoginFormState extends State<PhoneLoginForm> {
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
    widget.onSignedIn();
  }

  void _changeNumber() => setState(() {
    _codeSent = false;
    _error = null;
    _code.clear();
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: _codeSent ? _codeForm(text) : _phoneForm(text),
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
    ...widget.phoneFooter,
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
    FilledButton(onPressed: _signIn, child: Text(widget.submitLabel)),
    TextButton(onPressed: _changeNumber, child: const Text('Ganti nomor')),
  ];
}
