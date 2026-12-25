import 'package:flutter_test/flutter_test.dart';
import 'package:recytrack/core/formatters.dart';
import 'package:recytrack/core/validators.dart';

void main() {
  test('format rupiah memakai titik ribuan', () {
    expect(formatRupiah(500), 'Rp500');
    expect(formatRupiah(10000), 'Rp10.000');
    expect(formatRupiah(1250000), 'Rp1.250.000');
  });

  test('format tanggal dan jam memakai bahasa Indonesia', () {
    final date = DateTime(2026, 12, 28, 7, 5);
    expect(formatDayDate(date), 'Senin, 28 Des');
    expect(shortDayName(date), 'Sen');
    expect(formatTime(date), '07.05');
  });

  test('validasi nomor dan kode', () {
    expect(validatePhone('0812 0000 0000'), isNull);
    expect(validatePhone('12345'), isNotNull);
    expect(validateCode('123456'), isNull);
    expect(validateCode('123'), isNotNull);
    expect(validateRequired('  ', 'Nama'), 'Nama belum diisi.');
  });
}
