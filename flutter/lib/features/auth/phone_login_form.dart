import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../core/auth_scope.dart';
import '../../core/validators.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/motion.dart';

/// Formulir masuk dua langkah: nomor WhatsApp, lalu kode 6 angka.
class PhoneLoginForm extends StatefulWidget {
  const PhoneLoginForm({
    super.key,
    required this.submitLabel,
    required this.allowNewAccount,
    this.phoneFooter = const [],
  });

  final String submitLabel;

  /// Petugas harus sudah didaftarkan pengurus, warga boleh mendaftar sendiri.
  final bool allowNewAccount;

  /// Isi tambahan di bawah tombol kirim kode.
  final List<Widget> phoneFooter;

  @override
  State<PhoneLoginForm> createState() => _PhoneLoginFormState();
}

class _PhoneLoginFormState extends State<PhoneLoginForm> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<bool> _submit(String? error, Future<void> Function() action) async {
    setState(() => _error = error);
    if (error != null || _busy) return false;
    setState(() => _busy = true);
    final succeeded = await runAction(context, action);
    if (mounted) setState(() => _busy = false);
    return succeeded && mounted;
  }

  Future<void> _sendCode() async {
    final auth = AuthScope.read(context);
    final sent = await _submit(
      validatePhone(_phone.text),
      () => auth.sendCode(_phone.text, allowNewAccount: widget.allowNewAccount),
    );
    if (sent) setState(() => _codeSent = true);
  }

  Future<void> _signIn() async {
    final auth = AuthScope.read(context);
    final signedIn = await _submit(
      validateCode(_code.text),
      () => auth.verifyCode(_phone.text, _code.text),
    );
    if (!signedIn || !mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.start, (_) => false);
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
      // Kunci berganti di tiap langkah, jadi isinya muncul berurutan lagi.
      key: ValueKey(_codeSent),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: staggered(_codeSent ? _codeForm(text) : _phoneForm(text)),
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
    FilledButton(
      onPressed: _busy ? null : _sendCode,
      child: const Text('Kirim kode'),
    ),
    ...widget.phoneFooter,
  ];

  List<Widget> _codeForm(TextTheme text) => [
    Text('Masukkan kode', style: text.headlineLarge),
    Text('Kode dikirim lewat WhatsApp ke ${_phone.text}.'),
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
    FilledButton(
      onPressed: _busy ? null : _signIn,
      child: Text(widget.submitLabel),
    ),
    TextButton(onPressed: _changeNumber, child: const Text('Ganti nomor')),
  ];
}
