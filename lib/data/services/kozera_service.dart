/// Service: simulasi server dengan Future.delayed().
class KozeraService {
  const KozeraService({this.delay = const Duration(milliseconds: 700)});

  final Duration delay;

  Future<List<Map<String, dynamic>>> fetchJadwalPiket() =>
      Future.delayed(delay, _buildJadwalPiket);

  Future<List<Map<String, dynamic>>> fetchTugasPiket() =>
      Future.delayed(delay, () => _tugasPiket);

  Future<List<Map<String, dynamic>>> fetchInfoKos() =>
      Future.delayed(delay, () => _infoKos);

  Future<List<Map<String, dynamic>>> fetchTransaksiKas() =>
      Future.delayed(delay, () => _transaksiKas);

  // Dummy: pola piket (offset hari dari Senin) diulang untuk minggu ini
  // dan minggu depan, sehingga kalender selalu punya data.
  static const List<Map<String, dynamic>> _polaPiket = [
    {'namaPenghuni': 'Rina Amelia', 'nomorKamar': '101', 'offset': 0},
    {'namaPenghuni': 'Dewi Lestari', 'nomorKamar': '102', 'offset': 1},
    {'namaPenghuni': 'Sari Putri', 'nomorKamar': '103', 'offset': 2},
    {'namaPenghuni': 'Maya Anggraini', 'nomorKamar': '104', 'offset': 3},
    {'namaPenghuni': 'Nadia Safitri', 'nomorKamar': '105', 'offset': 4},
    {'namaPenghuni': 'Putri Ayu', 'nomorKamar': '201', 'offset': 5},
    {'namaPenghuni': 'Citra Dewanti', 'nomorKamar': '202', 'offset': 6},
    {'namaPenghuni': 'Fitri Handayani', 'nomorKamar': '203', 'offset': 0},
  ];

  static List<Map<String, dynamic>> _buildJadwalPiket() {
    final now = DateTime.now();
    final senin = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final hasil = <Map<String, dynamic>>[];
    var id = 1;
    for (final tambahan in [0, 7]) {
      for (final p in _polaPiket) {
        final tanggal = DateTime(
          senin.year,
          senin.month,
          senin.day + tambahan + (p['offset'] as int),
        );
        hasil.add({
          'id': id++,
          'namaPenghuni': p['namaPenghuni'],
          'nomorKamar': p['nomorKamar'],
          'tanggal': tanggal.toIso8601String(),
        });
      }
    }
    return hasil;
  }

  static const List<Map<String, dynamic>> _tugasPiket = [
    {'id': 1, 'judul': 'Menyapu halaman depan', 'penanggungJawab': 'Rina Amelia', 'hari': 'Senin', 'selesai': false},
    {'id': 2, 'judul': 'Mengepel lorong lantai 1', 'penanggungJawab': 'Dewi Lestari', 'hari': 'Selasa', 'selesai': false},
    {'id': 3, 'judul': 'Membersihkan dapur bersama', 'penanggungJawab': 'Sari Putri', 'hari': 'Rabu', 'selesai': true},
    {'id': 4, 'judul': 'Membuang sampah', 'penanggungJawab': 'Maya Anggraini', 'hari': 'Kamis', 'selesai': false},
    {'id': 5, 'judul': 'Membersihkan kamar mandi', 'penanggungJawab': 'Nadia Safitri', 'hari': 'Jumat', 'selesai': false},
    {'id': 6, 'judul': 'Merapikan ruang tamu', 'penanggungJawab': 'Putri Ayu', 'hari': 'Sabtu', 'selesai': true},
    {'id': 7, 'judul': 'Menyiram tanaman', 'penanggungJawab': 'Citra Dewanti', 'hari': 'Minggu', 'selesai': false},
  ];

  static const List<Map<String, dynamic>> _infoKos = [
    {
      'id': 1,
      'judul': 'Rapat Penghuni Bulanan',
      'isi': 'Rapat bulanan akan dilaksanakan Sabtu pukul 19.00 di ruang tamu. Mohon konfirmasi kehadiran.',
      'tanggal': '20 Nov 2026',
      'pembuat': 'Admin Kozera',
      'kategori': 'Pengumuman',
      'tipeRespons': 'hadir',
      'respons': null,
    },
    {
      'id': 2,
      'judul': 'Pembayaran Kas Bulan Desember',
      'isi': 'Kas dibayarkan setiap tanggal 1 sebesar Rp10.000. Konfirmasi jika sudah membayar.',
      'tanggal': '19 Nov 2026',
      'pembuat': 'Bendahara',
      'kategori': 'Pembayaran',
      'tipeRespons': 'sudah_belum',
      'respons': null,
    },
    {
      'id': 3,
      'judul': 'Peraturan Jam Malam',
      'isi': 'Pintu gerbang dikunci pukul 22.00. Tamu dilarang menginap tanpa izin pengelola.',
      'tanggal': '15 Nov 2026',
      'pembuat': 'Admin Kozera',
      'kategori': 'Peraturan',
      'tipeRespons': 'baca',
      'respons': null,
    },
    {
      'id': 4,
      'judul': 'Perbaikan Wi-Fi Lantai 2',
      'isi': 'Teknisi akan memperbaiki jaringan Wi-Fi lantai 2. Koneksi mungkin terputus sementara.',
      'tanggal': '12 Nov 2026',
      'pembuat': 'Admin Kozera',
      'kategori': 'Fasilitas',
      'tipeRespons': 'none',
      'respons': null,
    },
    {
      'id': 5,
      'judul': 'Kerja Bakti Akhir Pekan',
      'isi': 'Kerja bakti membersihkan halaman dan selokan. Apakah kamu bisa ikut?',
      'tanggal': '10 Nov 2026',
      'pembuat': 'Rina Amelia',
      'kategori': 'Pengumuman',
      'tipeRespons': 'ya_tidak',
      'respons': null,
    },
    {
      'id': 6,
      'judul': 'Tagihan Listrik Bersama',
      'isi': 'Tagihan listrik area bersama bulan ini sudah keluar. Mohon dibaca rinciannya di papan informasi.',
      'tanggal': '5 Nov 2026',
      'pembuat': 'Bendahara',
      'kategori': 'Pembayaran',
      'tipeRespons': 'baca',
      'respons': null,
    },
  ];

  static const List<Map<String, dynamic>> _transaksiKas = [
    {'id': 1, 'keterangan': 'Iuran kas Oktober', 'jumlah': 80000, 'pemasukan': true, 'tanggal': '1 Okt 2026'},
    {'id': 2, 'keterangan': 'Beli perlengkapan kebersihan', 'jumlah': 45000, 'pemasukan': false, 'tanggal': '8 Okt 2026'},
    {'id': 3, 'keterangan': 'Iuran kas November', 'jumlah': 70000, 'pemasukan': true, 'tanggal': '1 Nov 2026'},
    {'id': 4, 'keterangan': 'Ganti lampu lorong', 'jumlah': 35000, 'pemasukan': false, 'tanggal': '9 Nov 2026'},
    {'id': 5, 'keterangan': 'Denda keterlambatan', 'jumlah': 10000, 'pemasukan': true, 'tanggal': '12 Nov 2026'},
    {'id': 6, 'keterangan': 'Galon air bersama', 'jumlah': 40000, 'pemasukan': false, 'tanggal': '15 Nov 2026'},
    {'id': 7, 'keterangan': 'Donasi penghuni', 'jumlah': 50000, 'pemasukan': true, 'tanggal': '18 Nov 2026'},
  ];
}
