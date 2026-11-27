class TransaksiKas {
  final int id;
  final String keterangan;
  final int jumlah;
  final bool pemasukan;
  final String tanggal;

  const TransaksiKas({
    required this.id,
    required this.keterangan,
    required this.jumlah,
    required this.pemasukan,
    required this.tanggal,
  });

  factory TransaksiKas.fromJson(Map<String, dynamic> json) => TransaksiKas(
        id: json['id'] as int,
        keterangan: json['keterangan'] as String,
        jumlah: json['jumlah'] as int,
        pemasukan: json['pemasukan'] as bool,
        tanggal: json['tanggal'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'keterangan': keterangan,
        'jumlah': jumlah,
        'pemasukan': pemasukan,
        'tanggal': tanggal,
      };
}
