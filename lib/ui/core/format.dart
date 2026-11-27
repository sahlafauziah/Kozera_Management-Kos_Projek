String rupiah(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${negative ? '-' : ''}Rp$grouped';
}

const List<String> namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

const List<String> _namaHari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
];

/// Contoh: "Selasa, 25 November 2026".
String tanggalLengkap(DateTime d) =>
    '${_namaHari[d.weekday - 1]}, ${d.day} ${namaBulan[d.month - 1]} ${d.year}';

/// Contoh: "Sel, 25 Nov".
String tanggalSingkat(DateTime d) =>
    '${_namaHari[d.weekday - 1].substring(0, 3)}, ${d.day} '
    '${namaBulan[d.month - 1].substring(0, 3)}';
