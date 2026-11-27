class Hari {
  static const List<String> semua = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static String get hariIni => semua[DateTime.now().weekday - 1];
}
