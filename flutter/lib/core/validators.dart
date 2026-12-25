String? validatePhone(String value) {
  final digits = value.replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^08\d{8,11}$').hasMatch(digits)
      ? null
      : 'Isi nomor yang diawali 08, 10 sampai 13 angka.';
}

String? validateCode(String value) =>
    RegExp(r'^\d{6}$').hasMatch(value.trim()) ? null : 'Kode harus 6 angka.';

String? validateRequired(String? value, String label) =>
    (value ?? '').trim().isEmpty ? '$label belum diisi.' : null;
