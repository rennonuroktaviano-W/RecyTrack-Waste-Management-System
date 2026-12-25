const _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String formatRupiah(int amount) {
  final digits = amount.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  return 'Rp$digits';
}

/// [weekday] memakai konstanta [DateTime.monday] sampai [DateTime.sunday].
String weekdayName(int weekday) => _days[weekday - 1];

String dayName(DateTime date) => weekdayName(date.weekday);

String shortDayName(DateTime date) => dayName(date).substring(0, 3);

String formatDate(DateTime date) => '${date.day} ${_months[date.month - 1]}';

String formatDayDate(DateTime date) => '${dayName(date)}, ${formatDate(date)}';

String formatTime(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}.'
    '${date.minute.toString().padLeft(2, '0')}';

/// Jam dari [timeOfDay], dihitung dari tengah malam.
String formatClock(Duration timeOfDay) =>
    formatTime(DateTime(2000).add(timeOfDay));
