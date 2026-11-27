/// Data informasi: pengumuman/informasi kos (fitur buatan sendiri).
class InfoKos {
  final int id;
  final String judul;
  final String isi;
  final String tanggal;
  final String pembuat;
  final String kategori;

  /// none | ya_tidak | sudah_belum | hadir | baca
  final String tipeRespons;
  final String? respons;

  const InfoKos({
    required this.id,
    required this.judul,
    required this.isi,
    required this.tanggal,
    required this.pembuat,
    required this.kategori,
    required this.tipeRespons,
    this.respons,
  });

  static const List<String> kategoriList = [
    'Pengumuman',
    'Pembayaran',
    'Peraturan',
    'Fasilitas',
  ];

  static const Map<String, String> tipeResponsLabel = {
    'none': 'Tanpa respons',
    'ya_tidak': 'Ya / Tidak',
    'sudah_belum': 'Sudah / Belum',
    'hadir': 'Konfirmasi kehadiran',
    'baca': 'Konfirmasi dibaca',
  };

  List<String> get opsiRespons => switch (tipeRespons) {
        'ya_tidak' => ['Ya', 'Tidak'],
        'sudah_belum' => ['Sudah', 'Belum'],
        'hadir' => ['Hadir', 'Tidak Hadir'],
        'baca' => ['Sudah Dibaca'],
        _ => <String>[],
      };

  factory InfoKos.fromJson(Map<String, dynamic> json) => InfoKos(
        id: json['id'] as int,
        judul: json['judul'] as String,
        isi: json['isi'] as String,
        tanggal: json['tanggal'] as String,
        pembuat: json['pembuat'] as String,
        kategori: json['kategori'] as String,
        tipeRespons: json['tipeRespons'] as String,
        respons: json['respons'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'isi': isi,
        'tanggal': tanggal,
        'pembuat': pembuat,
        'kategori': kategori,
        'tipeRespons': tipeRespons,
        'respons': respons,
      };

  InfoKos copyWith({String? respons}) => InfoKos(
        id: id,
        judul: judul,
        isi: isi,
        tanggal: tanggal,
        pembuat: pembuat,
        kategori: kategori,
        tipeRespons: tipeRespons,
        respons: respons ?? this.respons,
      );
}
