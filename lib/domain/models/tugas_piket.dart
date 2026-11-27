/// Data aksi: tugas piket yang bisa dicentang selesai.
class TugasPiket {
  final int id;
  final String judul;
  final String penanggungJawab;
  final String hari;
  final bool selesai;

  const TugasPiket({
    required this.id,
    required this.judul,
    required this.penanggungJawab,
    required this.hari,
    required this.selesai,
  });

  factory TugasPiket.fromJson(Map<String, dynamic> json) => TugasPiket(
        id: json['id'] as int,
        judul: json['judul'] as String,
        penanggungJawab: json['penanggungJawab'] as String,
        hari: json['hari'] as String,
        selesai: json['selesai'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'penanggungJawab': penanggungJawab,
        'hari': hari,
        'selesai': selesai,
      };

  TugasPiket copyWith({
    int? id,
    String? judul,
    String? penanggungJawab,
    String? hari,
    bool? selesai,
  }) =>
      TugasPiket(
        id: id ?? this.id,
        judul: judul ?? this.judul,
        penanggungJawab: penanggungJawab ?? this.penanggungJawab,
        hari: hari ?? this.hari,
        selesai: selesai ?? this.selesai,
      );
}
